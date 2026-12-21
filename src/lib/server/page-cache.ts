import { version as buildVersion } from '$app/environment';
import type { RequestEvent } from '@sveltejs/kit';
import { TOKEN_COOKIE } from '$lib/server/research';

// Finished pages are kept in the Cloudflare Cache API, so that a page is built
// once per version of the data instead of on every visit. Building a page is
// where the Worker's CPU time goes: a table page takes tens of milliseconds and
// a long research page over a hundred, against a limit of 10 ms per request on
// the free plan.
//
// The key carries the build version, site_version (the archive, migration 0027)
// and research_version (the research pages, migration 0055). Every change to
// what a page shows raises one of the two, so a cached page is never stale;
// pages of older versions are simply never asked for again and age out.
//
// Only what every visitor sees alike is cached: GET requests for pages, without
// the cookie of a signed-in editor. Form results, redirects, errors, the CSV
// export and other endpoints go the normal way. Without the Cache API (the dev
// server, *.workers.dev) or before migration 0055 nothing is cached.

const MAX_AGE_SECONDS = 30 * 24 * 60 * 60;
// Endpoints that set their own caching, and form actions (?/name).
const NOT_A_PAGE = /\.(csv|xml|txt|md|png|svg|ico|js|css|json)$|\/files\/|\/__/;

async function versions(event: RequestEvent) {
	const db = event.platform?.env.DB;
	if (!db) return null;
	try {
		const row = await db
			.prepare(
				`SELECT (SELECT version FROM site_version WHERE id = 1) AS site,
				        (SELECT version FROM research_version WHERE id = 1) AS research`
			)
			.first<{ site: number | null; research: number | null }>();
		return row && row.site !== null && row.research !== null ? row : null;
	} catch {
		// research_version does not exist before migration 0055.
		return null;
	}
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
		// In-page navigation asks for a page's data (…/__data.json). SvelteKit
		// hands that request over with the address of the page itself, so without
		// this line it would be answered with the cached HTML of the page.
		event.isDataRequest ||
		NOT_A_PAGE.test(url.pathname) ||
		[...url.searchParams.keys()].some((name) => name.startsWith('/')) ||
		(request.headers.get('cookie') ?? '').includes(`${TOKEN_COOKIE}=`)
	) {
		return build();
	}
	const version = await versions(event);
	if (!version) return build();

	const parameters = new URLSearchParams(url.searchParams);
	parameters.sort();
	const key = `${url.origin}/__page/${buildVersion}/${version.site}/${version.research}${url.pathname}${parameters.size ? `?${parameters}` : ''}`;
	const hit = await cache.match(key);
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
	if (
		response.status !== 200 ||
		!(response.headers.get('content-type') ?? '').startsWith('text/html') ||
		response.headers.has('set-cookie')
	) {
		return response;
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
