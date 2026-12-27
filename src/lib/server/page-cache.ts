import { version as buildVersion } from '$app/environment';
import type { RequestEvent } from '@sveltejs/kit';
import { TOKEN_COOKIE } from '$lib/server/research';
import { powerOfRequest } from '$lib/server/power-version';
import { requestVersions } from '$lib/server/cache';

// Finished pages are kept in the Cloudflare Cache API, so that a page is built
// once per version of the data instead of on every visit. Building a page is
// where the Worker's CPU time goes: a table page takes tens of milliseconds and
// a long research page over a hundred, against a limit of 10 ms per request on
// the free plan.
//
// The key carries the build version, a version of the data and research_version
// (the research pages, migration 0055). The data version is that of the page's
// power for a category page (migration 0082) and site_version (migration 0027)
// for every other page. Every change to what a page shows raises the version it
// is kept under, so a cached page is never stale; pages of older versions are
// simply never asked for again and age out.
//
// Only what every visitor sees alike is cached: GET requests for pages and
// for their data (in-page navigation), the sitemap and the CSV export, without
// the cookie of a signed-in editor. Form
// results, redirects, errors and other endpoints go the normal way. Without the Cache API (the dev
// server, *.workers.dev) or before migration 0055 nothing is cached.

const MAX_AGE_SECONDS = 30 * 24 * 60 * 60;
// Endpoints that set their own caching, and form actions (?/name).
const NOT_A_PAGE = /\.(csv|xml|txt|md|png|svg|ico|js|css|json)$|\/files\/|\/__/;
// Two endpoints are cached like pages: both are built from the database and
// asked for often by crawlers, and both change only with the data.
const CACHED_FILES = new Set(['/sitemap.xml', '/export.csv']);
const CACHED_TYPES = /^(text\/html|application\/xml|text\/xml|text\/csv)/;

// The version a page is kept under: that of its power for a category page or a
// category's export (migration 0082), and site_version for every other page.
async function versions(event: RequestEvent) {
	const db = event.platform?.env.DB;
	if (!db) return null;
	const power = powerOfRequest(event.url);
	// Read once per request and shared with the query caches (cache.ts).
	const shared = requestVersions(event.platform);
	const reading = db
		.prepare(
			`SELECT ${power ? '(SELECT version FROM power_versions WHERE exponent = ?)' : '(SELECT version FROM site_version WHERE id = 1)'} AS site,
			        (SELECT version FROM research_version WHERE id = 1) AS research`
		)
		.bind(...(power ? [power] : []))
		.first<{ site: number | null; research: number | null }>()
		// research_version does not exist before migration 0055, power_versions
		// not before migration 0082.
		.catch(() => null);
	const own = reading.then((row) => row?.site ?? null);
	if (power) shared.powers.set(power, own);
	else shared.site = own;
	shared.research = reading.then((row) => row?.research ?? null);
	const row = await reading;
	return row && row.site !== null && row.research !== null
		? { site: `${power ? `power-${power}-` : ''}${row.site}`, research: row.research }
		: null;
}

export async function cachedPage(
	event: RequestEvent,
	build: () => Promise<Response>
): Promise<Response> {
	const cache = event.platform?.caches?.default;
	const { request, url } = event;
	if (
		!cache ||
		request.method !== 'GET' ||
		(NOT_A_PAGE.test(url.pathname) && !CACHED_FILES.has(url.pathname)) ||
		[...url.searchParams.keys()].some((name) => name.startsWith('/')) ||
		(request.headers.get('cookie') ?? '').includes(`${TOKEN_COOKIE}=`)
	) {
		return build();
	}
	const version = await versions(event);
	if (!version) return build();

	const parameters = new URLSearchParams(url.searchParams);
	parameters.sort();
	// In-page navigation, and the pointer resting on a link, ask for a page's
	// data (…/__data.json) and not for the page. SvelteKit hands that request
	// over with the address of the page itself, so it is kept under a key of its
	// own, with the list of loaders the browser asked for. Building the data is
	// most of building the page; left out of the cache, every click and every
	// hover built it again, and those were the requests that ran out of CPU time.
	const data = event.isDataRequest
		? `/__data/${new URL(request.url).searchParams.get('x-sveltekit-invalidated') ?? 'all'}`
		: '';
	const key = `${url.origin}/__page/${buildVersion}/${version.site}/${version.research}${data}${url.pathname}${parameters.size ? `?${parameters}` : ''}`;
	// For scripts/measure-rows.mjs, on a developer's machine only: build the page
	// although it is cached, as after a deploy.
	const measuring = Boolean(event.platform?.env.COUNT_ROWS);
	const rebuild = measuring && request.headers.has('x-skip-page-cache');
	// As a data center that has nothing in its cache yet.
	if (measuring && request.headers.has('x-skip-query-cache')) {
		requestVersions(event.platform).skipCache = true;
	}
	const hit = rebuild ? undefined : await cache.match(key);
	if (hit) {
		// The stored copy carries a long lifetime for the cache; the browser must
		// ask again every time, since the page changes with the data.
		const headers = new Headers(hit.headers as unknown as Headers);
		headers.set('cache-control', 'no-cache');
		headers.set('x-page-cache', 'hit');
		headers.delete('age');
		return new Response(hit.body as unknown as BodyInit, { status: 200, headers });
	}

	const response = await build();
	const type = response.headers.get('content-type') ?? '';
	if (
		response.status !== 200 ||
		!(data ? type.startsWith('application/json') : CACHED_TYPES.test(type)) ||
		response.headers.has('set-cookie')
	) {
		return response;
	}
	// Data that is a redirect or an error is answered with 200 as well; only
	// the data of a page is kept. (Inside a text of the page the quotes are
	// escaped, so the second test cannot match one.)
	if (data) {
		const text = await response.clone().text();
		if (!text.startsWith('{"type":"data"') || text.includes('"type":"error"')) return response;
	}
	const headers = new Headers(response.headers);
	headers.set('cache-control', `public, max-age=${MAX_AGE_SECONDS}`);
	const stored = new Response(response.clone().body, { status: 200, headers });
	// The DOM and workers-types declarations differ; at runtime they are one class.
	const put = cache.put(key, stored as unknown as Parameters<typeof cache.put>[1]);
	event.platform!.ctx.waitUntil(put);
	response.headers.set('x-page-cache', 'miss');
	return response;
}
