import type { RequestHandler } from './$types';
import { createQueryCache } from '$lib/server/cache';

export const GET: RequestHandler = async ({ platform, url }) => {
	const db = platform?.env.DB;
	const cached = createQueryCache(platform, url.origin);
	const rows = db
		? await cached('sitemap', () =>
				db
					.prepare(
						`SELECT id, exponent, submission_count
				 FROM categories
				 ORDER BY exponent DESC, id`
					)
					.all<{
						id: string;
						exponent: number;
						submission_count: number;
					}>()
			)
		: { results: [] };
	const urls = [
		'https://powersums.jorisperrenet.com/',
		'https://powersums.jorisperrenet.com/references/'
	];
	// Last-modified dates are known for research pages only (their latest revision).
	const modified = new Map<string, string>();
	for (const { id, exponent, submission_count } of rows.results) {
		const path = `https://powersums.jorisperrenet.com/${exponent}${exponent === 1 ? 'st' : exponent === 2 ? 'nd' : exponent === 3 ? 'rd' : 'th'}-powers/${id}/`;
		const pages = Math.max(1, Math.ceil(Number(submission_count) / 100));
		for (let page = 1; page <= pages; page += 1) {
			urls.push(page === 1 ? path : `${path}?page=${page}`);
		}
	}
	// Research posts change without bumping site_version, so they are read live.
	if (db) {
		urls.push('https://powersums.jorisperrenet.com/research/');
		const posts = await db
			.prepare(
				`SELECT p.slug, r.created_at AS edited_at
				 FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
				 WHERE p.state = 'published' ORDER BY p.slug`
			)
			.all<{ slug: string; edited_at: string }>();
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
				`  <url><loc>${url}</loc>${modified.has(url) ? `<lastmod>${modified.get(url)}</lastmod>` : ''}</url>`
		)
		.join('\n')}\n</urlset>\n`;
	return new Response(body, {
		headers: {
			'content-type': 'application/xml; charset=utf-8',
			'cache-control': 'public, max-age=3600'
		}
	});
};
