// Turning a revision into the HTML that is stored and served. Pure functions
// (no database, no SvelteKit), so that the same code runs in the Worker and in
// the pre-rendering script (scripts/render-research.mjs).
import {
	plainExcerpt,
	renderExcerpt,
	renderMarkdown,
	renderTitle,
	type CategoryPaths,
	type Heading
} from './markdown';

// Raise this whenever the renderer's output changes (markdown.ts, KaTeX): the
// stored pages of an older version are then ignored and rendered again.
export const RENDER_VERSION = 1;

export const EXCERPT_LENGTH = 170;

export type RenderedPage = {
	html: string;
	sourcesHtml: string;
	furtherHtml: string;
	meta: { headings: Heading[]; description: string };
};

export type RenderedSummary = { titleHtml: string; excerptHtml: string };

export function renderPage(
	revision: { body: string; sources: string; further: string },
	paths?: CategoryPaths
): RenderedPage {
	const body = renderMarkdown(revision.body, paths);
	return {
		html: body.html,
		sourcesHtml: revision.sources ? renderMarkdown(revision.sources, paths).html : '',
		furtherHtml: revision.further ? renderMarkdown(revision.further, paths).html : '',
		meta: {
			headings: body.headings.filter((heading) => heading.level <= 3),
			description: plainExcerpt(revision.body, 180)
		}
	};
}

// `bodyStart` is the beginning of the text; the teaser needs no more than that.
export function renderSummary(title: string, bodyStart: string): RenderedSummary {
	return {
		titleHtml: renderTitle(title),
		excerptHtml: renderExcerpt(bodyStart, EXCERPT_LENGTH)
	};
}

// "k,m,n" → path of the category's page, as the renderer wants it.
export function categoryPathsFrom(
	rows: { id: string; exponent: number; left_count: number; right_count: number }[]
): CategoryPaths {
	const paths: CategoryPaths = {};
	for (const row of rows) {
		const tens = row.exponent % 100;
		const suffix =
			tens >= 11 && tens <= 13 ? 'th' : (['th', 'st', 'nd', 'rd'][row.exponent % 10] ?? 'th');
		paths[`${row.exponent},${row.left_count},${row.right_count}`] =
			`/${row.exponent}${suffix}-powers/${row.id}/`;
	}
	return paths;
}
