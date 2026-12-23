import type { Handle } from '@sveltejs/kit';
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
	const response = await answer({ event, resolve });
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

// Programs that walk the web, by the name they give themselves.
const CRAWLER = /bot\b|bot\/|crawl|spider|indexer|externalhit|externalagent|slurp/i;

// The Multigrade page links to every combination of powers: a million
// addresses, each a page of its own to build. The links are marked nofollow
// and the selections noindex, but a crawler that follows them anyway (Meta's,
// in December 2026, at seventy pages a minute) uses up the processor time and
// the requests of a day. A crawler is refused a selection here, before
// anything is read or built; the full list stays open to it.
function refusedCrawler(event: Parameters<Handle>[0]['event']) {
	if (!event.url.pathname.startsWith('/multigrade')) return null;
	if (!event.url.searchParams.has('k') && !event.url.searchParams.has('shape')) return null;
	if (!CRAWLER.test(event.request.headers.get('user-agent') ?? '')) return null;
	return new Response('Selections of the Multigrade page are not open to crawlers.\n', {
		status: 403,
		headers: { 'content-type': 'text/plain; charset=utf-8', 'x-robots-tag': 'noindex' }
	});
}

const answer: Handle = async ({ event, resolve }) =>
	refusedCrawler(event) ??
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
