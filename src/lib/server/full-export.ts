import type { D1Database } from '@cloudflare/workers-types';

// Every solution of the site as one CSV file, for people who process them
// with their own programs: one row per solution, the terms as plain numbers.
// The file is built at most once a day and kept in the bucket EXPORTS
// (src/routes/download/+server.ts), so a download reads nothing from the
// database.

export const EXPORT_COLUMNS = [
	'id',
	'category',
	'kind',
	'exponent',
	'left_count',
	'right_count',
	'powers',
	'left_terms',
	'right_terms',
	'family',
	'contributor',
	'date',
	'sources'
];

// Rows per read: a response of D1 has a size limit, and terms can be long.
const CHUNK = 4000;

function csvCell(value: string) {
	return /[",\r\n]/.test(value) ? `"${value.replaceAll('"', '""')}"` : value;
}

// '[3,"12345678901234567890"]' -> '3 12345678901234567890'
function terms(json: string) {
	return (JSON.parse(json) as (string | number)[]).join(' ');
}

// ',2,4,' -> '2 4'
function tokens(list: string | null) {
	return (list ?? '').split(',').filter(Boolean);
}

type Solution = {
	position: number;
	id: string;
	category_id: string | null;
	exponent: number;
	left_count: number;
	right_count: number;
	format: string;
	powers: string | null;
	left_terms: string;
	right_terms: string;
	family_k: string | null;
	contributor_id: number;
	discovered_at: string;
	tool_text: string | null;
};

async function everyRow<Row>(
	db: D1Database,
	query: (after: number) => Promise<{ results: (Row & { position: number })[] }>,
	each: (row: Row) => void
) {
	for (let after = 0; ;) {
		const { results } = await query(after);
		for (const row of results) each(row);
		if (results.length < CHUNK) return;
		after = results[results.length - 1].position;
	}
}

export async function buildFullExport(db: D1Database): Promise<{ text: string; rows: number }> {
	const [contributors, resources, submissionLinks, multigradeLinks] = await Promise.all([
		db.prepare('SELECT id, name FROM contributors').all<{ id: number; name: string }>(),
		db
			.prepare('SELECT id, title, url FROM resources')
			.all<{ id: number; title: string; url: string }>(),
		db
			.prepare(
				`SELECT submission_id AS id, resource_id FROM submission_resources
				 ORDER BY CASE role WHEN 'tool' THEN 0 ELSE 1 END, rowid DESC`
			)
			.all<{ id: string; resource_id: number }>(),
		db
			.prepare(
				`SELECT multigrade_id AS id, resource_id FROM multigrade_resources
				 ORDER BY CASE role WHEN 'tool' THEN 0 ELSE 1 END, rowid DESC`
			)
			.all<{ id: string; resource_id: number }>()
	]);
	const nameOf = new Map(contributors.results.map((row) => [row.id, row.name]));
	const citationOf = new Map(
		resources.results.map((row) => [row.id, `${row.title || 'Tool / source'} — ${row.url}`])
	);
	const linksOf = new Map<string, number[]>();
	for (const { id, resource_id } of [...submissionLinks.results, ...multigradeLinks.results]) {
		const list = linksOf.get(id);
		if (!list) linksOf.set(id, [resource_id]);
		else if (!list.includes(resource_id)) list.push(resource_id);
	}

	const lines = [EXPORT_COLUMNS.join(',')];
	const add = (row: Solution) => {
		const links = (linksOf.get(row.id) ?? []).map((id) => citationOf.get(id) ?? '');
		const sources = (links.length ? links : [row.tool_text ?? '']).filter(Boolean).join('; ');
		// The powers an identity holds for: its exponent and the lower ones
		// recorded with it. A multigrade lists all of them itself.
		const powers = row.category_id
			? [...tokens(row.powers), String(row.exponent)]
			: tokens(row.powers);
		lines.push(
			[
				row.id,
				row.category_id ?? '',
				row.format,
				String(row.exponent),
				String(row.left_count),
				String(row.right_count),
				powers.join(' '),
				terms(row.left_terms),
				terms(row.right_terms),
				row.family_k ?? '',
				nameOf.get(row.contributor_id) ?? '',
				row.discovered_at.slice(0, 10),
				sources
			]
				.map(csvCell)
				.join(',')
		);
	};

	await everyRow<Solution>(
		db,
		(after) =>
			db
				.prepare(
					`SELECT s.rowid AS position, s.id, s.category_id, c.exponent, c.left_count,
					        c.right_count, c.format, s.also_exponents AS powers, s.left_terms,
					        s.right_terms, s.family_k, s.contributor_id, s.discovered_at, s.tool_text
					 FROM submissions s JOIN categories c ON c.id = s.category_id
					 WHERE s.rowid > ? ORDER BY s.rowid LIMIT ${CHUNK}`
				)
				.bind(after)
				.all<Solution>(),
		add
	);
	await everyRow<Solution>(
		db,
		(after) =>
			db
				.prepare(
					`SELECT rowid AS position, id, NULL AS category_id, exponent, left_count,
					        right_count, 'multigrade' AS format, exponents AS powers, left_terms,
					        right_terms, NULL AS family_k, contributor_id, discovered_at, tool_text
					 FROM multigrades WHERE rowid > ? ORDER BY rowid LIMIT ${CHUNK}`
				)
				.bind(after)
				.all<Solution>(),
		add
	);
	return { text: `${lines.join('\r\n')}\r\n`, rows: lines.length - 1 };
}
