import type { RequestHandler } from './$types';
import { createQueryCache } from '$lib/server/cache';
import { indexableSelections, selectionAddress, writtenPowers } from '$lib/multigrade-selections';

export const GET: RequestHandler = async ({ platform, url }) => {
	const db = platform?.env.DB;
	// The list changes only when a category gets its first solution (or the set
	// of categories changes), so it is kept under that version and survives the
	// arrival of every other solution.
	const cached = createQueryCache(platform, url.origin, 'categories');
	const rows = db
		? await cached('sitemap', async () => {
				const found = await db
					.prepare(`SELECT id, exponent FROM categories WHERE submission_count > 0`)
					.all<{ id: string; exponent: number }>();
				// Sorted here: sorting in the query would read the table twice.
				return {
					results: found.results.sort(
						(left, right) => right.exponent - left.exponent || left.id.localeCompare(right.id)
					)
				};
			})
		: { results: [] };
	const urls = [
		'https://powersums.jorisperrenet.com/',
		'https://powersums.jorisperrenet.com/multigrade/',
		'https://powersums.jorisperrenet.com/references/',
		'https://powersums.jorisperrenet.com/research/',
		'https://powersums.jorisperrenet.com/research/search-coverage/',
		// The overview of all families: a route of its own, not a research post.
		'https://powersums.jorisperrenet.com/research/parameterizations/'
	];
	// Last-modified dates are known for research pages only (their latest revision).
	const modified = new Map<string, string>();
	// A category without a solution has nothing for a search engine to show, and
	// there are well over a thousand of them. It is listed once it has one.
	for (const { id, exponent } of rows.results) {
		const path = `https://powersums.jorisperrenet.com/${exponent}${exponent === 1 ? 'st' : exponent === 2 ? 'nd' : exponent === 3 ? 'rd' : 'th'}-powers/${id}/`;
		// Only the first page of a category is listed. Its later pages (?page=N) are
		// reached through the paging links; listing hundreds of them here made search
		// engines spend their visits on near-identical lists.
		urls.push(path);
	}
	// The Multigrade page's selections that are pages of their own: the systems of
	// powers the archive has solutions of, alone and with each of their shapes
	// (src/lib/multigrade-selections.ts). Smallest systems first.
	if (db) {
		const groups = await createQueryCache(
			platform,
			url.origin,
			'multigrade'
		)('sitemap-multigrades', () =>
			db
				.prepare(
					`SELECT exponent AS top, left_count AS a, right_count AS b, powers AS also
					 FROM multigrade_groups`
				)
				.all<{ top: number; a: number; b: number; also: string }>()
				.catch(() => ({ results: [] }))
		);
		const keys = [
			...indexableSelections(
				groups.results.map(({ top, a, b, also }) => ({ powers: writtenPowers(top, also), a, b }))
			)
		].sort((left, right) => left.localeCompare(right, 'en', { numeric: true }));
		for (const key of keys) urls.push(selectionAddress(key));
	}
	// Research posts have a version of their own (migration 0055).
	if (db) {
		const posts = await createQueryCache(
			platform,
			url.origin,
			'research'
		)('sitemap-posts', () =>
			db
				.prepare(
					`SELECT p.slug, r.created_at AS edited_at
					 FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
					 WHERE p.state = 'published' ORDER BY p.slug`
				)
				.all<{ slug: string; edited_at: string }>()
		);
		for (const { slug, edited_at } of posts.results) {
			const address = `https://powersums.jorisperrenet.com/research/${slug}/`;
			urls.push(address);
			// SQLite's "YYYY-MM-DD hh:mm:ss" is UTC.
			modified.set(address, `${edited_at.replace(' ', 'T')}Z`);
		}
	}
	const body = `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls
		.map(
			(url) =>
				`  <url><loc>${url.replaceAll('&', '&amp;')}</loc>${modified.has(url) ? `<lastmod>${modified.get(url)}</lastmod>` : ''}</url>`
		)
		.join('\n')}\n</urlset>\n`;
	return new Response(body, {
		headers: {
			'content-type': 'application/xml; charset=utf-8',
			'cache-control': 'public, max-age=3600'
		}
	});
};
