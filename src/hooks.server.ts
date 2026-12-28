import type { Handle, HandleServerError } from '@sveltejs/kit';
import { isDatabaseError, unavailable } from '$lib/server/database-error';
import { cachedPage } from '$lib/server/page-cache';
import { countRows } from '$lib/server/row-counter';

// A research page's text is megabytes of typeset HTML. Passing it through the
// page's data would make the server build and escape it twice (once in the
// page, once in the data for the browser) and send it twice. Instead the page
// writes a short marker where the text belongs, the page's load puts the HTML
// in event.locals, and the HTML is put in place of the marker here, as the
// response is written.
//
// The finished page is then kept per data version (src/lib/server/page-cache.ts).
//
// With COUNT_ROWS set (local development only) the rows the database reads and
// writes for the request are reported in response headers (row-counter.ts).
export const handle: Handle = async ({ event, resolve }) => {
	const platform = event.platform;
	const counting = platform?.env.COUNT_ROWS ? countRows(platform.env.DB) : null;
	if (platform && counting) {
		// A copy, so that the shared environment keeps its own database.
		(event as { platform?: App.Platform }).platform = {
			...platform,
			env: { ...platform.env, DB: counting.db }
		};
	}
	const response = await answerOrUnavailable({ event, resolve });
	if (!counting) return response;
	const counted = new Response(response.body, response);
	counted.headers.set('x-d1-rows-read', String(counting.totals.read));
	counted.headers.set('x-d1-rows-written', String(counting.totals.written));
	counted.headers.set('x-d1-queries', String(counting.totals.queries));
	// The five statements that read the most, as "rows x runs: statement".
	const heaviest = [...counting.totals.heaviest]
		.sort((left, right) => right[1].read - left[1].read)
		.slice(0, 5)
		.map(([query, { read, runs }]) => `${read} x${runs}: ${query}`);
	if (heaviest.length) {
		counted.headers.set('x-d1-heaviest', encodeURIComponent(heaviest.join(' | ')));
	}
	return counted;
};

// The site is served over https only. A request over http is sent on to the same
// address there, so that search engines keep one address per page instead of
// two. A local server has no https and is left alone: it answers under the
// site's name too, and is told apart by COUNT_ROWS, which only .dev.vars sets.
function redirectedToHttps(event: Parameters<Handle>[0]['event']) {
	if (
		event.url.protocol !== 'http:' ||
		event.url.hostname !== 'powersums.jorisperrenet.com' ||
		// Never redirect a request that Cloudflare says came over https.
		event.request.headers.get('x-forwarded-proto') === 'https' ||
		event.platform?.env.COUNT_ROWS
	) {
		return null;
	}
	return new Response(null, {
		status: 308,
		headers: { location: `https://${event.url.host}${event.url.pathname}${event.url.search}` }
	});
}

// A page whose load fails is answered by SvelteKit with its error page, after
// it has reported the error here; a failure before that (the version of the
// data, page-cache.ts) is thrown. When the database is what failed, both are
// answered 503 (database-error.ts).
export const handleError: HandleServerError = ({ error, event }) => {
	if (isDatabaseError(error)) event.locals.databaseFailed = true;
};

const answerOrUnavailable: Handle = async (input) => {
	try {
		const response = await answer(input);
		return input.event.locals.databaseFailed ? unavailable() : response;
	} catch (error) {
		if (isDatabaseError(error)) return unavailable();
		throw error;
	}
};

const answer: Handle = async ({ event, resolve }) =>
	redirectedToHttps(event) ??
	cachedPage(event, async () =>
		resolve(event, {
			transformPageChunk: ({ html }) => {
				const parts = event.locals.researchHtml;
				if (!parts) return html;
				return html.replace(
					/<!--research:([a-z0-9-]+)-->/g,
					(marker, part: string) => parts[part] ?? marker
				);
			}
		})
	);
