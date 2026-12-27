// Reports how many database rows each of a list of pages reads, on the local
// preview (npm run build && npm run preview, with COUNT_ROWS=1 in .dev.vars).
//
//   node scripts/measure-rows.mjs [base URL] [path ...]
//
// The caches are emptied by raising the versions in the local database.
// "first" is a page as the first one visited after everything changed (as
// after a deploy), when it also builds the pieces pages share; "later" is the
// same page when another category page was visited before it; "other" is the
// page after a change to a different power (a solution of 12th powers), which
// should leave a category page in the cache; "deploy" is the page built again
// with the data unchanged, as after a deploy that leaves the server code alone;
// "elsewhere" is the page built in a data center that has nothing in its cache,
// when another one built it before: the results kept in the database
// (stored_results, src/lib/server/cache.ts) are read as one row each; "again"
// is a repeat visit.
import { execFileSync } from 'node:child_process';

const base = process.argv[2]?.startsWith('http') ? process.argv[2] : 'http://localhost:4173';
const given = process.argv.slice(2).filter((argument) => argument.startsWith('/'));
const paths = given.length
	? given
	: [
			'/',
			'/6th-powers/6-3-3/',
			'/6th-powers/6-3-3/?page=2',
			'/6th-powers/6-3-3/?sort=date',
			'/5th-powers/5-5-n/',
			'/5th-powers/5-5-n/?page=5',
			'/4th-powers/4-1-4/',
			'/20th-powers/20-1-58/',
			'/14th-powers/14-5-9/',
			'/references/',
			'/research/',
			'/research/search-coverage/',
			'/multigrade/',
			'/multigrade/?k=2,6',
			'/multigrade/?k=2,6&page=3',
			'/sitemap.xml',
			'/export.csv?category=6-3-3'
		];

const WARM_UP = '/8th-powers/8-4-4/';

function run(command) {
	execFileSync('npx', ['wrangler', 'd1', 'execute', 'manifold', '--local', '--command', command], {
		stdio: 'ignore'
	});
}
const emptyCaches = () =>
	run(
		'UPDATE site_version SET version = version + 1 WHERE id = 1; UPDATE power_versions SET version = version + 1; UPDATE page_versions SET version = version + 1'
	);
// What the triggers do when a solution of 12th powers is added.
const changeOtherPower = () =>
	run(
		'UPDATE site_version SET version = version + 1 WHERE id = 1; UPDATE power_versions SET version = version + 1 WHERE exponent = 12'
	);

async function visit(path, rebuild = false, elsewhere = false) {
	// wrangler dev keeps responses that allow it (the sitemap, the export) in an
	// HTTP cache of its own; no-cache makes the request reach the Worker.
	const response = await fetch(base + path, {
		redirect: 'follow',
		headers: {
			'cache-control': 'no-cache',
			...(rebuild ? { 'x-skip-page-cache': '1' } : {}),
			...(elsewhere ? { 'x-skip-query-cache': '1' } : {})
		}
	});
	await response.arrayBuffer();
	const header = (name) => response.headers.get(name);
	return {
		status: response.status,
		read: Number(header('x-d1-rows-read') ?? NaN),
		queries: Number(header('x-d1-queries') ?? NaN),
		cache: header('x-page-cache') ?? ''
	};
}

console.log(
	'rows read (queries)   first        later        other       deploy    elsewhere        again   page'
);
const totals = { first: 0, later: 0, other: 0, deploy: 0, elsewhere: 0 };
for (const path of paths) {
	emptyCaches();
	const alone = await visit(path);
	emptyCaches();
	await visit(WARM_UP);
	const warmed = await visit(path);
	changeOtherPower();
	const other = await visit(path);
	const deploy = await visit(path, true);
	const elsewhere = await visit(path, true, true);
	const again = await visit(path);
	totals.first += alone.read;
	totals.later += warmed.read;
	totals.other += other.read;
	totals.deploy += deploy.read;
	totals.elsewhere += elsewhere.read;
	const cell = (visit) =>
		`${String(visit.read).padStart(7)} (${String(visit.queries).padStart(2)})`;
	console.log(
		`${' '.repeat(14)}${cell(alone)} ${cell(warmed)} ${cell(other)} ${cell(deploy)} ${cell(elsewhere)} ${cell(again)}   ${path}${alone.status === 200 ? '' : `  [${alone.status}]`}`
	);
}
console.log(
	`totals for ${paths.length} pages: first ${totals.first.toLocaleString('en-US')}, later ${totals.later.toLocaleString('en-US')}, other ${totals.other.toLocaleString('en-US')}, deploy ${totals.deploy.toLocaleString('en-US')}, elsewhere ${totals.elsewhere.toLocaleString('en-US')} rows`
);
