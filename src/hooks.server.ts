import type { Handle } from '@sveltejs/kit';
import { cachedPage } from '$lib/server/page-cache';

// A research page's text is megabytes of typeset HTML. Passing it through the
// page's data would make the server build and escape it twice (once in the
// page, once in the data for the browser) and send it twice. Instead the page
// writes a short marker where the text belongs, the page's load puts the HTML
// in event.locals, and the HTML is put in place of the marker here, as the
// response is written.
//
// The finished page is then kept per data version (src/lib/server/page-cache.ts).
export const handle: Handle = async ({ event, resolve }) =>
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
