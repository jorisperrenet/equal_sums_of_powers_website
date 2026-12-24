// Stored renderings of research pages (migration 0051). A page is typeset once
// per revision, by the pre-rendering script or on its first visit, and served
// from the database afterwards: typesetting a long note on every request
// exceeded the Worker's CPU limit.
import type { D1Database } from '@cloudflare/workers-types';
import { createQueryCache } from '$lib/server/cache';
import {
	RENDER_VERSION,
	categoryPathsFrom,
	renderPage,
	renderSummary,
	type RenderedPage,
	type RenderedSummary
} from '$lib/render-core';

// A D1 value may hold 2 MB; pieces of this many characters stay well below it.
const PIECE = 400_000;

type Context = { waitUntil(promise: Promise<unknown>): void } | undefined;

export async function loadRendered(db: D1Database, revisionId: number) {
	const rows = await db
		.prepare(
			`SELECT part, chunk FROM post_renderings
			 WHERE revision_id = ? AND version = ? ORDER BY part, seq`
		)
		.bind(revisionId, RENDER_VERSION)
		.all<{ part: 'html' | 'sources' | 'further' | 'meta'; chunk: string }>();
	if (!rows.results.length) return null;
	const parts = { html: '', sources: '', further: '', meta: '' };
	for (const row of rows.results) parts[row.part] += row.chunk;
	if (!parts.meta) return null;
	try {
		const page: RenderedPage = {
			html: parts.html,
			sourcesHtml: parts.sources,
			furtherHtml: parts.further,
			meta: JSON.parse(parts.meta)
		};
		return page;
	} catch {
		return null;
	}
}

export async function storeRendered(db: D1Database, revisionId: number, page: RenderedPage) {
	const insert = db.prepare(
		'INSERT INTO post_renderings (revision_id, part, seq, version, chunk) VALUES (?, ?, ?, ?, ?)'
	);
	const statements = [
		// Earlier versions of the same page no longer need their stored HTML either.
		db
			.prepare(
				`DELETE FROM post_renderings WHERE revision_id IN (
				   SELECT id FROM post_revisions
				   WHERE post_id = (SELECT post_id FROM post_revisions WHERE id = ?))`
			)
			.bind(revisionId)
	];
	const parts: [string, string][] = [
		['html', page.html],
		['sources', page.sourcesHtml],
		['further', page.furtherHtml],
		['meta', JSON.stringify(page.meta)]
	];
	for (const [part, text] of parts) {
		for (let at = 0, seq = 0; at < text.length; at += PIECE, seq += 1) {
			statements.push(
				insert.bind(revisionId, part, seq, RENDER_VERSION, text.slice(at, at + PIECE))
			);
		}
	}
	await db.batch(statements);
}

// The stored page of a revision; rendered and stored now if it is missing.
// The addresses of the equality categories, which a page links its (k, a, b)
// to. Close to two thousand rows: a caller that renders several pages in one
// request reads them once and hands them to renderedPage.
export async function loadCategoryPaths(db: D1Database) {
	const categories = await db
		.prepare(
			`SELECT id, exponent, left_count, right_count FROM categories
			 WHERE format = 'equality' AND id = exponent || '-' || left_count || '-' || right_count`
		)
		.all<{ id: string; exponent: number; left_count: number; right_count: number }>();
	return categoryPathsFrom(categories.results);
}

// The same addresses from the cache of the data center, kept until a category
// is added. A page that has to be typeset again (a new revision, or all pages
// after RENDER_VERSION rises) then reads a version number and not the two
// thousand rows; without this, typesetting every page once after such a deploy
// read over two million rows.
export function cachedCategoryPaths(
	db: D1Database,
	platform: App.Platform | undefined,
	origin: string
): () => ReturnType<typeof loadCategoryPaths> {
	return () =>
		createQueryCache(
			platform,
			origin,
			'categories'
		)('render-category-paths', () => loadCategoryPaths(db));
}

export async function renderedPage(
	db: D1Database,
	context: Context,
	revision: { id: number; body: string; sources: string; further: string },
	paths?: () => ReturnType<typeof loadCategoryPaths>
): Promise<RenderedPage> {
	const stored = await loadRendered(db, revision.id);
	if (stored) return stored;
	const page = renderPage(revision, await (paths ?? (() => loadCategoryPaths(db)))());
	const saved = storeRendered(db, revision.id, page).catch((cause) => {
		console.error('storing a rendering failed:', cause instanceof Error ? cause.message : cause);
	});
	if (context) context.waitUntil(saved);
	else await saved;
	return page;
}

// Title and teaser for lists: the stored ones when they are current, otherwise
// rendered now and stored for the next visit.
export function summaryOf(
	db: D1Database,
	context: Context,
	row: {
		revision_id: number;
		title: string;
		excerpt: string;
		title_html: string | null;
		excerpt_html: string | null;
		render_version: number | null;
	}
): RenderedSummary {
	if (row.render_version === RENDER_VERSION && row.title_html !== null) {
		return { titleHtml: row.title_html, excerptHtml: row.excerpt_html ?? '' };
	}
	const summary = renderSummary(row.title, row.excerpt);
	const saved = db
		.prepare(
			'UPDATE post_revisions SET title_html = ?, excerpt_html = ?, render_version = ? WHERE id = ?'
		)
		.bind(summary.titleHtml, summary.excerptHtml, RENDER_VERSION, row.revision_id)
		.run()
		.catch((cause) => {
			console.error('storing a summary failed:', cause instanceof Error ? cause.message : cause);
		});
	context?.waitUntil(saved);
	return summary;
}

export { RENDER_VERSION };
