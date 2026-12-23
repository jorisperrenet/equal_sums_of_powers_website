// What it costs when every page of the site is read for the first time, as
// after a deploy that changed the server code: the caches are emptied, then
// each page is asked for once (the local preview with COUNT_ROWS=1, see
// scripts/measure-rows.mjs). Prints the rows read in total, by kind of page,
// and the most expensive pages.
import { execFileSync } from 'node:child_process';

const base = 'http://localhost:4173';
const run = (command, json = false) =>
	execFileSync(
		'npx',
		[
			'wrangler',
			'd1',
			'execute',
			'manifold',
			'--local',
			...(json ? ['--json'] : []),
			'--command',
			command
		],
		{ stdio: json ? ['ignore', 'pipe', 'ignore'] : 'ignore', maxBuffer: 64 * 1024 * 1024 }
	);
const rows = (command) => JSON.parse(run(command, true)).flatMap((batch) => batch.results ?? []);
const ordinal = (n) => `${n}${n === 1 ? 'st' : n === 2 ? 'nd' : n === 3 ? 'rd' : 'th'}`;

const categories = rows(
	'SELECT id, exponent, submission_count FROM categories ORDER BY exponent, id'
);
const posts = rows("SELECT slug FROM posts WHERE state = 'published'");
const pages = [
	...[
		'/',
		'/references/',
		'/research/',
		'/research/search-coverage/',
		'/multigrade/',
		'/sitemap.xml'
	].map((path) => ({ path, kind: 'site pages' })),
	...posts.map(({ slug }) => ({ path: `/research/${slug}/`, kind: 'research notes' })),
	...categories.flatMap(({ id, exponent, submission_count }) => {
		const path = `/${ordinal(exponent)}-powers/${id}/`;
		const kind = submission_count ? 'categories with solutions' : 'empty categories';
		// The later pages of a long category, as a crawler following the paging links.
		const more = Array.from(
			{ length: Math.min(Math.ceil(submission_count / 200), 200) - 1 },
			(_, index) => ({ path: `${path}?page=${index + 2}`, kind: 'later pages of categories' })
		);
		return [{ path, kind }, ...(more.length > 0 ? more : [])];
	})
];

run(
	'UPDATE site_version SET version = version + 1 WHERE id = 1; UPDATE power_versions SET version = version + 1; UPDATE page_versions SET version = version + 1; UPDATE research_version SET version = version + 1 WHERE id = 1'
);
const byKind = new Map();
const costly = [];
let total = 0;
for (const { path, kind } of pages) {
	const response = await fetch(base + path, { headers: { 'cache-control': 'no-cache' } });
	await response.arrayBuffer();
	const read = Number(response.headers.get('x-d1-rows-read') ?? 0);
	total += read;
	const entry = byKind.get(kind) ?? { pages: 0, read: 0 };
	entry.pages += 1;
	entry.read += read;
	byKind.set(kind, entry);
	costly.push([read, path]);
}
console.log(`${pages.length} pages, ${total.toLocaleString('en-US')} rows read`);
for (const [kind, { pages: count, read }] of byKind) {
	console.log(
		`  ${kind.padEnd(28)} ${String(count).padStart(5)} pages ${read.toLocaleString('en-US').padStart(10)} rows (${Math.round(read / count)} per page)`
	);
}
console.log('most expensive:');
for (const [read, path] of costly.sort((left, right) => right[0] - left[0]).slice(0, 12)) {
	console.log(`  ${String(read).padStart(7)}  ${path}`);
}
