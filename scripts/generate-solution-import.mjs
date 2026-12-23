// Writes migrations that import the solutions of a file of verified solutions
// (one JSON object per line: powers, a, b, left, right, found, and category for
// a solution of a category), in the cheap way the README describes.
//
//   node scripts/generate-solution-import.mjs to-contribute/multigrades/solutions.jsonl 0095
//
// Every stored value is computed here, with the functions the site itself
// uses, so that no trigger writes a row a second time: the powers a solution
// holds for (signed ones included), its largest term, its identity key. A
// solution is left out when the Multigrade page does not take its numbers of
// terms (src/lib/multigrade-limits.ts) or when the local database has it
// already, so run `npm run db:pull` first if production may be ahead.
//
// Multigrades without a category go in parts of PART_SIZE rows, each a
// migration of its own, because Cloudflare allows a limited number of rows
// written per day: a part can be applied on its own day. Within a part the
// counting is done once after the rows (migration 0088). The few solutions of
// categories go in one last migration and are counted by the triggers.

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { alsoExponents, alsoToken, serializeAlso } from '../src/lib/multigrade.ts';
import { categoryEdges, tableAccepts } from '../src/lib/multigrade-limits.ts';
import { maxTermKey, serializeTerms } from '../src/lib/terms.ts';

const PART_SIZE = 3500;
// One statement stays well below D1's limit of 100 kB.
const STATEMENT_BYTES = 80_000;
const CONTRIBUTOR = 'Joris Perrenet';
const DISCOVERED = '2026-12-23T00:00:00Z';

const [input, firstNumber] = process.argv.slice(2);
if (!input || !/^\d{4}$/.test(firstNumber ?? '')) {
	process.stderr.write('Give the file of solutions and the number of the first migration.\n');
	process.exit(1);
}
const root = fileURLToPath(new URL('..', import.meta.url));
const wrangler = fileURLToPath(
	new URL('../node_modules/wrangler/bin/wrangler.js', import.meta.url)
);
function execute(query) {
	const execution = spawnSync(
		process.execPath,
		[wrangler, 'd1', 'execute', 'manifold', '--local', '--command', query, '--json'],
		{ encoding: 'utf8', maxBuffer: 256 * 1024 * 1024, cwd: root }
	);
	if (execution.error || execution.status !== 0) {
		process.stderr.write(execution.stderr || execution.stdout || String(execution.error));
		process.exit(1);
	}
	return JSON.parse(execution.stdout).flatMap((batch) => batch.results ?? []);
}

const categories = execute('SELECT id, exponent, left_count, right_count, format FROM categories');
const categoryById = new Map(categories.map((category) => [category.id, category]));
const edges = categoryEdges(
	categories.filter(
		(category) =>
			category.format === 'equality' &&
			category.id === `${category.exponent}-${category.left_count}-${category.right_count}`
	)
);
const storedMultigrades = new Set(
	execute('SELECT left_terms, right_terms FROM multigrades').map(
		(row) => `${row.left_terms}=${row.right_terms}`
	)
);

// How a solution was found, as the tool of its row. A solution taken from a
// family names the family as its method, in the form the Multigrade page
// already uses ("J. Chernick (method, 1937)"); the names are those of the
// source the families were read from, Math.SE question 5158923.
function toolOf(found) {
	if (found.startsWith('exhaustive')) return 'Brute force';
	const family = [
		[/^Chernick family/, 'J. Chernick (method, 1937)'],
		[/^Sinha family/, 'Sinha (method)'],
		[/^Letac-Sinha family/, 'Letac and Sinha (method)'],
		[/^Wroblewski-Piezas family/, 'Wroblewski and Piezas (method)'],
		[/^Wroblewski family/, 'Wroblewski (method)'],
		[/^Piezas /, 'T. Piezas (method)'],
		[/^Vepir /, 'Vepir (method, 2026)']
	].find(([pattern]) => pattern.test(found));
	if (!family) throw new Error(`No tool is known for: ${found}`);
	return family[1];
}

const quote = (value) =>
	value === null
		? 'NULL'
		: typeof value === 'number'
			? String(value)
			: `'${String(value).replaceAll("'", "''")}'`;

const multigrades = [];
const inCategories = [];
const left_out = { 'not taken by the Multigrade page': 0, 'already stored': 0 };
const lines = readFileSync(input, 'utf8').split('\n').filter(Boolean);
for (const line of lines) {
	const solution = JSON.parse(line);
	const left = solution.left.map(BigInt);
	const right = solution.right.map(BigInt);
	const exponent = Math.max(...solution.powers);
	const also = alsoExponents(left, right, exponent);
	const row = {
		exponent,
		leftCount: left.length,
		rightCount: right.length,
		left: serializeTerms(left),
		right: serializeTerms(right),
		maxTerm: maxTermKey([...left, ...right]),
		tool: toolOf(solution.found)
	};
	if (solution.category) {
		const category = categoryById.get(solution.category);
		if (!category || category.format !== 'equality') {
			throw new Error(`${solution.category} is not an equality category of the local database.`);
		}
		inCategories.push({
			...row,
			category: category.id,
			also: serializeAlso(also),
			key: `${left.join(',')}=${right.join(',')}`
		});
		continue;
	}
	const powers = [...also.map((entry) => entry.exponent), exponent];
	if (!tableAccepts(edges, powers, left.length, right.length)) {
		left_out['not taken by the Multigrade page'] += 1;
		continue;
	}
	if (storedMultigrades.has(`${row.left}=${row.right}`)) {
		left_out['already stored'] += 1;
		continue;
	}
	multigrades.push({ ...row, exponents: `,${[...also.map(alsoToken), exponent].join(',')},` });
}
// The solutions of categories that are stored already, by their identity key.
const keys = new Set();
for (const category of new Set(inCategories.map((row) => row.category))) {
	for (const row of execute(
		`SELECT identity_key FROM submissions WHERE category_id = '${category}'`
	)) {
		keys.add(`${category}/${row.identity_key}`);
	}
}
const newInCategories = inCategories.filter((row) => {
	if (!keys.has(`${row.category}/${row.key}`)) return true;
	left_out['already stored'] += 1;
	return false;
});

// INSERT ... SELECT over a list of values, cut into statements of bounded size.
function inserts(head, tail, rows) {
	const statements = [];
	let current = [];
	let size = 0;
	const flush = () => {
		if (current.length) statements.push(`${head}\n${current.join(',\n')}\n${tail}`);
		current = [];
		size = 0;
	};
	for (const row of rows) {
		if (size + row.length > STATEMENT_BYTES) flush();
		current.push(row);
		size += row.length + 2;
	}
	flush();
	return statements;
}

// Ids go on after those of an earlier run.
const [{ earlier }] = execute(
	"SELECT COUNT(*) AS earlier FROM multigrades WHERE id LIKE 'search-20261223-%'"
);
let number = Number(firstNumber);
const written = [];
const parts = Math.ceil(multigrades.length / PART_SIZE);
for (let part = 0; part < parts; part += 1) {
	const rows = multigrades.slice(part * PART_SIZE, (part + 1) * PART_SIZE);
	const id = (index) =>
		`search-20261223-${String(earlier + part * PART_SIZE + index + 1).padStart(5, '0')}`;
	const name = `${String(number).padStart(4, '0')}_multigrades_from_searches_part_${part + 1}.sql`;
	const sql = [
		`-- Multigrades found on 23 December 2026, part ${part + 1} of ${parts}: ${rows.length} solutions.`,
		'--',
		'-- Exhaustive searches (all terms up to a bound, per system of powers and numbers',
		'-- of terms) and solutions generated from known families; bounds, methods and',
		'-- sources are in to-contribute/multigrades/README.md. Every solution was checked',
		'-- in exact arithmetic for each power it is listed under, is primitive, has no',
		'-- term on both sides, and is within src/lib/multigrade-limits.ts.',
		'--',
		'-- Written by scripts/generate-solution-import.mjs. The rows carry their largest',
		'-- term and their powers, and the counting is done once after them (migration',
		'-- 0088), which is what keeps this at about 8 rows written per solution.',
		'',
		`INSERT OR IGNORE INTO contributors (name) VALUES (${quote(CONTRIBUTOR)});`,
		'',
		'UPDATE deferred_bookkeeping SET active = 1 WHERE id = 1;',
		'',
		...inserts(
			`INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms,
   exponents, tool_text, max_term, discovered_at)
SELECT v.column1, v.column2, v.column3, v.column4, c.id, v.column5, v.column6,
       v.column7, v.column8, v.column9, ${quote(DISCOVERED)}
FROM (VALUES`,
			`) v JOIN contributors c ON c.name = ${quote(CONTRIBUTOR)};\n`,
			rows.map(
				(row, index) =>
					`  (${[id(index), row.exponent, row.leftCount, row.rightCount, row.left, row.right, row.exponents, row.tool, row.maxTerm].map(quote).join(', ')})`
			)
		),
		'UPDATE deferred_bookkeeping SET active = 0 WHERE id = 1;',
		'',
		'-- Counted once: the counts behind the grid of the Multigrade page, its version',
		'-- and the version of the site.',
		`INSERT INTO multigrade_groups (exponent, left_count, right_count, powers, count)
SELECT exponent, left_count, right_count, exponents, COUNT(*) FROM multigrades
WHERE id BETWEEN ${quote(id(0))} AND ${quote(id(rows.length - 1))}
GROUP BY exponent, left_count, right_count, exponents
ON CONFLICT (exponent, left_count, right_count, powers)
DO UPDATE SET count = count + excluded.count;`,
		'',
		`UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade';`,
		'UPDATE site_version SET version = version + 1 WHERE id = 1;',
		''
	].join('\n');
	writeFileSync(`${root}migrations/${name}`, sql);
	written.push(`${name}: ${rows.length} multigrades`);
	number += 1;
}
if (newInCategories.length) {
	const name = `${String(number).padStart(4, '0')}_category_solutions_from_families.sql`;
	const sql = [
		`-- ${newInCategories.length} solutions of existing categories, generated on 23 December 2026 from known`,
		'-- families (sources in to-contribute/multigrades/README.md) and checked in exact',
		'-- arithmetic. The rows carry their largest term, identity key and lower powers,',
		'-- so that no trigger writes them a second time; the triggers count them.',
		'-- Written by scripts/generate-solution-import.mjs.',
		'',
		`INSERT OR IGNORE INTO contributors (name) VALUES (${quote(CONTRIBUTOR)});`,
		'',
		...inserts(
			`INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, also_exponents,
   max_term, discovered_at, identity_key)
SELECT v.column1, v.column2, c.id, v.column3, v.column4, v.column5, v.column6,
       v.column7, ${quote(DISCOVERED)}, v.column8
FROM (VALUES`,
			`) v JOIN contributors c ON c.name = ${quote(CONTRIBUTOR)};\n`,
			newInCategories.map(
				(row, index) =>
					`  (${[`search-20261223-c${String(index + 1).padStart(3, '0')}`, row.category, row.left, row.right, row.tool, row.also, row.maxTerm, row.key].map(quote).join(', ')})`
			)
		)
	].join('\n');
	writeFileSync(`${root}migrations/${name}`, sql);
	written.push(`${name}: ${newInCategories.length} solutions of categories`);
}
console.log(
	[
		`${lines.length} solutions read; left out: ${Object.entries(left_out)
			.map(([reason, count]) => `${count} ${reason}`)
			.join(', ')}.`,
		...written
	].join('\n')
);
