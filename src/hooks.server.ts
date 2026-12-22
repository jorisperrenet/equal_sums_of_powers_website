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
	return counted;
};

const answer: Handle = async ({ event, resolve }) =>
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
