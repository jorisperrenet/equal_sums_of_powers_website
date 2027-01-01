import type { PageServerLoad } from './$types';
import katex from 'katex';
import { createQueryCache } from '$lib/server/cache';
import { contributorNames } from '$lib/server/contributors';
import { loadPowers, powerPath } from '$lib/server/power-version';
import { multigradeEquationTex } from '$lib/category-tex';
import { parseAlso, sharedSigns } from '$lib/multigrade';
import { parseStoredTerms } from '$lib/terms';
import { writeEntries } from '$lib/signed-powers';
import {
	categoryEdges,
	gridRows,
	possibleShape,
	possibleSignedShape,
	shapeAllowed,
	type CategoryEdges
} from '$lib/multigrade-limits';
import { indexableSelections, selectionKey } from '$lib/multigrade-selections';
import {
	allFamilies,
	familiesForPowers,
	gradesForPowers,
	loadStepRows
} from '$lib/server/parameterizations';
import type { Family, Grade } from '$lib/parameterization';

// The Multigrade page: every solution that holds for more than one power. It
// reads two stores: the solutions of the categories that also hold for a lower
// power (submissions.also_exponents), and the multigrades whose numbers of
// terms have no category (the multigrades table, migration 0080).

const PAGE_SIZE = 100;
// The lists of powers to typeset for a cell of the grid: those its solutions
// really hold for, or the picked powers when it has none or too many to read.
const writtenSets = (cell: { sets: Set<string> } | undefined, picked: number[]) =>
	cell && cell.sets.size >= 1 && cell.sets.size <= 3 ? [...cell.sets].sort() : [picked.join(',')];
const MAX_POWER = 20;

// The formulas of the panel that explains the notation, shown before any power
// is picked. Typeset once per Worker.
const tex = (formula: string) => katex.renderToString(formula);
const NOTATION = {
	plainLabel: tex('((k=k_1,\\dots,k_m),\\,a,\\,b)'),
	plainEquation: tex('x_1^k+\\cdots+x_a^k=y_1^k+\\cdots+y_b^k,\\quad k=k_1,\\dots,k_m'),
	signedLabel: tex('((k=2,4;\\,\\pm 1,3,5),\\,4,\\,6)'),
	signedEquation: tex('7^k+7^k+14^k+14^k=(-1)^k+2^k+4^k+10^k+12^k+15^k,\\quad k=1,\\dots,5'),
	aLeB: tex('a\\le b'),
	fewest: tex('m'),
	fewestLonger: tex('m+1')
};

// One group of solutions that share their largest power, their numbers of
// terms and the powers they hold for.
// `written` is the list of powers as it is typeset: the powers that hold only
// with signs on some terms come last under one ± (signed-powers.ts), so
// k = 2, 4, 6; ±1 is told apart from k = 1, 2, 4, 6.
type Group = {
	top: number;
	a: number;
	b: number;
	powers: number[];
	// All its powers, signed ones too.
	own: number[];
	written: string;
	// The list of powers as stored, which the index is searched by.
	also: string;
	count: number;
};

type Row = {
	id: string;
	category_id: string | null;
	exponent: number;
	left_count: number;
	right_count: number;
	left_terms: string;
	right_terms: string;
	also: string;
	username: string;
	created_at: string;
	date_note: string | null;
	tool_text: string | null;
	// [[left], [right]] with the signs under which every power holds, if stored.
	signed_terms: string | null;
};

// The powers named in ?k=1,2,6, without repeats and in order.
function pickedPowers(value: string | null) {
	const powers = (value ?? '')
		.split(',')
		.filter((token) => /^\d{1,2}$/.test(token))
		.map(Number)
		.filter((power) => power >= 1 && power <= MAX_POWER);
	return [...new Set(powers)].sort((left, right) => left - right);
}

// The terms written with their signs, (\pm x_1)^k, for a pick with signs allowed.
function signedTex(tex: string) {
	return tex.replace(/([xy])_\{([^}]+)\}\^\{k\}/g, '(\\pm $1_{$2})^{k}');
}

// The one choice of signs under which a row's signed powers hold, as the
// multigrade table stores it, for a row that has none stored: at most 10 terms,
// as when the powers were found.
function foundSigns(row: Row): string | null {
	const signedPowers = parseAlso(row.also)
		.filter((entry) => entry.signed)
		.map((entry) => entry.exponent);
	if (!signedPowers.length) return null;
	const choice = sharedSigns(
		parseStoredTerms(row.left_terms),
		parseStoredTerms(row.right_terms),
		signedPowers
	);
	return choice ? JSON.stringify([choice.left.map(String), choice.right.map(String)]) : null;
}

export const load: PageServerLoad = async ({ platform, url }) => {
	const db = platform?.env.DB;
	const picked = pickedPowers(url.searchParams.get('k'));
	// ?signed=1 lets the terms carry signs: a solution is listed when the
	// picked odd powers hold with one choice of signs (the even ones hold
	// either way). It is a view, never a page of its own.
	const signed = url.searchParams.get('signed') === '1';
	const withSigns = (tex: string) => (signed ? signedTex(tex) : tex);
	const shapeMatch = (url.searchParams.get('shape') ?? '').match(/^(\d{1,2}),(\d{1,2})$/);
	const page = Math.max(1, Number.parseInt(url.searchParams.get('page') ?? '1', 10) || 1);
	// ?order=largest lists the rows from the largest term down: the same index
	// read backwards, so the end of a long list costs no more than its start.
	const largestFirst = url.searchParams.get('order') === 'largest';
	const direction = largestFirst ? 'DESC' : 'ASC';
	const empty = {
		picked,
		signed,
		shape: null as [number, number] | null,
		parameterizations: [] as Family[],
		gridGrades: {} as Record<string, Grade>,
		powers: [] as { exponent: number; path: string; total: number }[],
		counts: [] as { power: number; count: number }[],
		grid: [] as {
			a: number;
			cells: { b: number; count: number; within: boolean; closed: boolean; sets: string[] }[];
		}[],
		// The typeset equation for the picked powers and the selected shape.
		readout: '',
		notation: picked.length ? null : NOTATION,
		heading: '',
		columns: [] as number[],
		rows: [] as (Row & {
			path: string | null;
			resources: { id: number; number: number; title: string; role: 'tool' | 'source' }[];
		})[],
		total: 0,
		indexable: false,
		pages: [] as string[],
		largestFirst,
		page,
		pageSize: PAGE_SIZE
	};
	if (!db) return empty;
	// What the page lists is kept under its own version (migration 0087), which
	// rises only when a multigrade changes; the bar of powers follows the site.
	const cached = createQueryCache(platform, url.origin, 'multigrade');
	const siteCached = createQueryCache(platform, url.origin);
	const categoriesCached = createQueryCache(platform, url.origin, 'categories');

	// The bar of powers, and the numbers of terms the categories of the largest
	// picked power have: the grid needs no other power's categories.
	const powers = await siteCached('powers', () => loadPowers(db));
	const top = picked.length ? Math.max(...picked) : null;
	const edgesFor = async (power: number) =>
		categoryEdges(
			(
				await categoriesCached(`equality-shapes/${power}`, () =>
					db
						.prepare(
							`SELECT exponent, left_count, right_count FROM categories
							 WHERE exponent = ? AND format = 'equality'
							   AND id = exponent || '-' || left_count || '-' || right_count`
						)
						.bind(power)
						.all<{ exponent: number; left_count: number; right_count: number }>()
				)
			).results
		);
	const edges = top ? await edgesFor(top) : categoryEdges([]);

	// Every multigrade, grouped: a few hundred groups instead of thousands of
	// rows. The counts are kept in multigrade_groups.
	type Grouped = { top: number; a: number; b: number; also: string; count: number };
	const grouped = (
		await cached('multigrade-groups', () =>
			db
				.prepare(
					`SELECT exponent AS top, left_count AS a, right_count AS b, powers AS also, count
					 FROM multigrade_groups`
				)
				.all<Grouped>()
		)
	).results;
	const groups: Group[] = grouped.map(({ top, a, b, also, count }) => ({
		top,
		a,
		b,
		count,
		also,
		// A pick of a power finds the solutions that hold for it as written; with
		// signs allowed, also those that hold for it with their one choice of signs.
		powers: [
			...new Set([
				...parseAlso(also)
					.filter((entry) => signed || !entry.signed)
					.map((entry) => entry.exponent),
				top
			])
		],
		// Every power of the group, signed ones too: its own system, whose limits
		// are those of the same powers without signs.
		own: [...new Set([...parseAlso(also).map((entry) => entry.exponent), top])],
		written: writeEntries(
			[
				...parseAlso(also).filter((entry) => entry.exponent !== top),
				{ exponent: top, signed: false }
			],
			'tex'
		)
	}));

	const holds = (group: Group, wanted: number[]) =>
		wanted.every((power) => group.powers.includes(power));
	const matching = groups.filter((group) => holds(group, picked));
	const sum = (list: Group[]) => list.reduce((total, group) => total + group.count, 0);
	// How many solutions are left when a power is added to the ones picked.
	const counts = Array.from({ length: MAX_POWER }, (_, index) => ({
		power: index + 1,
		count: sum(matching.filter((group) => group.powers.includes(index + 1)))
	}));

	// The grid of numbers of terms, once two powers are picked: the shapes the
	// picked powers allow, and beyond them the shapes of solutions that hold for
	// further powers as well (which allow more terms).
	// A cell is closed when it lists solutions but none of their own systems
	// takes that shape any more: they were stored under the limits before
	// 31 December 2026, and stay.
	type Cell = { b: number; count: number; within: boolean; closed: boolean; sets: string[] };
	const perShape = new Map<string, { count: number; sets: Set<string>; groups: Group[] }>();
	for (const group of matching) {
		const key = `${group.a},${group.b}`;
		const entry = perShape.get(key) ?? { count: 0, sets: new Set<string>(), groups: [] };
		entry.count += group.count;
		entry.sets.add(group.written);
		entry.groups.push(group);
		perShape.set(key, entry);
	}
	const edgesOf = new Map<number, CategoryEdges>(top ? [[top, edges]] : []);
	const closedShapes = new Set<string>();
	if (picked.length >= 2) {
		for (const [key, entry] of perShape) {
			const [a, b] = key.split(',').map(Number);
			if (shapeAllowed(edges, picked, a, b)) continue;
			let open = false;
			for (const group of entry.groups) {
				const largest = Math.max(...group.own);
				if (!edgesOf.has(largest)) edgesOf.set(largest, await edgesFor(largest));
				if (shapeAllowed(edgesOf.get(largest)!, group.own, a, b)) {
					open = true;
					break;
				}
			}
			if (!open) closedShapes.add(key);
		}
	}
	const cellsOf = new Map<number, Map<number, Cell>>();
	const put = (a: number, b: number, within: boolean) => {
		const found = perShape.get(`${a},${b}`);
		const row = cellsOf.get(a) ?? new Map<number, Cell>();
		row.set(b, {
			b,
			count: found?.count ?? 0,
			within,
			closed: !within && closedShapes.has(`${a},${b}`),
			sets: [...(found?.sets ?? [])].sort()
		});
		cellsOf.set(a, row);
	};
	// Which numbers of terms have a family that holds for all the picked powers
	// (migration 0089). Each gets a cell of the grid, with or without a stored
	// solution, so that its families can be opened from there.
	// Every published shape is read once and kept (the category pages share the
	// entry): a pick then costs no read of its own, however many there are.
	const researchCached = createQueryCache(platform, url.origin, 'research');
	const familyShapes =
		picked.length >= 2
			? (await researchCached('parameterization-steps', () => loadStepRows(db))).shapes
			: [];
	const gridGrades = gradesForPowers(familyShapes, picked, signed);
	// A pick that no solution and no family holds for still gets the grid: it
	// shows which numbers of terms take a submission. The cells come from the
	// category edges and the groups above, so the grid reads nothing more; only
	// the list of families is left out for such a pick.
	const nothing = picked.length > 0 && !matching.length && !Object.keys(gridGrades).length;
	if (picked.length >= 2) {
		for (const [a, [from, to]] of gridRows(edges, picked, signed)) {
			for (let b = from; b <= to; b += 1) {
				if (shapeAllowed(edges, picked, a, b)) put(a, b, true);
			}
		}
		for (const key of perShape.keys()) {
			const [a, b] = key.split(',').map(Number);
			if (!cellsOf.get(a)?.has(b)) put(a, b, shapeAllowed(edges, picked, a, b));
		}
		// A family whose positive solutions hold for all the picked powers cannot
		// have fewer terms than possibleShape allows; one that reaches such a shape
		// only with terms that cancel or change sign gets no cell.
		for (const key of Object.keys(gridGrades)) {
			const [a, b] = key.split(',').map(Number);
			if (signed ? !possibleSignedShape(picked, a, b) : !possibleShape(picked.length, a, b))
				continue;
			if (!cellsOf.get(a)?.has(b)) put(a, b, shapeAllowed(edges, picked, a, b));
		}
	}
	const drawnRows = [...cellsOf.keys()];
	const grid = drawnRows.length
		? Array.from({ length: Math.max(...drawnRows) - Math.min(...drawnRows) + 1 }, (_, index) => {
				const a = Math.min(...drawnRows) + index;
				return {
					a,
					cells: [...(cellsOf.get(a)?.values() ?? [])].sort((left, right) => left.b - right.b)
				};
			})
		: [];
	const allColumns = grid.flatMap((row) => row.cells.map((cell) => cell.b));
	const columns = allColumns.length
		? Array.from(
				{ length: Math.max(...allColumns) - Math.min(...allColumns) + 1 },
				(_, index) => Math.min(...allColumns) + index
			)
		: [];
	// Any cell of the grid can be selected, one without a solution too: its
	// equation and the families known for it are shown all the same.
	const shape: [number, number] | null =
		shapeMatch && cellsOf.get(Number(shapeMatch[1]))?.has(Number(shapeMatch[2]))
			? [Number(shapeMatch[1]), Number(shapeMatch[2])]
			: null;
	const listed = shape
		? matching.filter((group) => group.a === shape[0] && group.b === shape[1])
		: matching;
	const total = sum(listed);

	// The rows of this page, smallest first unless asked otherwise. The index (migration 0081) has one
	// row per multigrade and power, in order of size, so the page is read from
	// the rows of one power, the picked one with the fewest solutions, and the
	// other picked powers are checked on those rows. The picked powers and the
	// shape are whole numbers checked above, so they are written into the statement.
	const holding = (power: number) => sum(groups.filter((group) => group.powers.includes(power)));
	const lead = picked.length
		? picked.reduce((best, power) => (holding(power) < holding(best) ? power : best))
		: 0;
	const conditions = [
		// The lead power too: the index also has a row for a power that holds
		// only with signs.
		...picked.map((power) =>
			signed && power % 2 === 1
				? `(powers LIKE '%,${power},%' OR powers LIKE '%,${power}s,%')`
				: `powers LIKE '%,${power},%'`
		),
		...(shape ? [`left_count = ${shape[0]}`, `right_count = ${shape[1]}`] : [])
	];
	// The groups of the pick are known from the counts, each with its numbers of
	// terms and its list of powers, and the index of migration 0016 finds the
	// rows of a group directly. Where the pick has fewer solutions than the lead
	// power would have to be read through for this page, only those are read:
	// ?k=6,8,9 read all 1,500 solutions of ninth powers to list twelve.
	const throughLead =
		holding(lead) * Math.min(1, (page * PAGE_SIZE) / Math.max(total, 1)) + PAGE_SIZE;
	const direct =
		picked.length > 0 &&
		listed.length <= 150 &&
		total < throughLead &&
		listed.every((group) => /^[0-9s,]+$/.test(group.also));
	const groupsOfPick = listed
		.map((group) => `(${group.a}, ${group.b}, '${group.also}')`)
		.join(', ');
	type Listed = {
		id: string;
		source: 's' | 'm';
		exponent: number;
		left_count: number;
		right_count: number;
	};
	const order = `ORDER BY max_term ${direction}, discovered_at ${direction}, id ${direction}
		 LIMIT ${PAGE_SIZE} OFFSET ${(page - 1) * PAGE_SIZE}`;
	const throughThePower = () =>
		db
			.prepare(
				`SELECT id, source, exponent, left_count, right_count FROM multigrade_powers
				 WHERE power = ${lead} ${conditions.map((condition) => `AND ${condition}`).join(' ')}
				 ${order}`
			)
			.all<Listed>();
	const listRows = () =>
		direct
			? db
					.prepare(
						`SELECT id, source, exponent, left_count, right_count
						 FROM multigrade_powers INDEXED BY multigrade_powers_by_shape
						 WHERE power = ${lead}
						   AND (left_count, right_count, powers) IN (VALUES ${groupsOfPick})
						 ${order}`
					)
					.all<Listed>()
			: throughThePower();
	// A pick without solutions, or a page past the last one, is answered from
	// the counts above and reads nothing: most of the million possible picks
	// are empty, and a crawler may ask for any of them.
	const loadRows = () =>
		cached(
			`multigrade-rows:${signed ? 'signed:' : ''}${picked.join('.')}:${shape?.join('.') ?? ''}:${largestFirst ? 'largest:' : ''}${page}`,
			async () => {
				const listed = (await listRows()).results;
				// The rows themselves, by id, from the store each one lives in. Their
				// largest power and numbers of terms are in the index already, and the
				// contributors' names are read once each.
				type Stored = Omit<Row, 'username' | 'exponent' | 'left_count' | 'right_count'> & {
					contributor_id: number;
				};
				const details = new Map<string, Stored>();
				const fetch = async (source: 's' | 'm', statement: (marks: string) => string) => {
					const ids = listed.filter((row) => row.source === source).map((row) => row.id);
					for (let start = 0; start < ids.length; start += 90) {
						const chunk = ids.slice(start, start + 90);
						const found = await db
							.prepare(statement(chunk.map(() => '?').join(', ')))
							.bind(...chunk)
							.all<Stored>();
						for (const row of found.results) details.set(row.id, row);
					}
				};
				await fetch(
					's',
					(marks) =>
						`SELECT id, category_id, contributor_id, left_terms, right_terms,
					        also_exponents AS also, discovered_at AS created_at, date_note,
					        tool_text, NULL AS signed_terms
					 FROM submissions WHERE id IN (${marks})`
				);
				await fetch(
					'm',
					(marks) =>
						`SELECT id, NULL AS category_id, contributor_id, left_terms, right_terms,
					        exponents AS also, discovered_at AS created_at, date_note,
					        tool_text, signed_terms
					 FROM multigrades WHERE id IN (${marks})`
				);
				const names = await contributorNames(
					db,
					[...details.values()].map((row) => row.contributor_id)
				);
				return listed.flatMap((row): Row[] => {
					const stored = details.get(row.id);
					if (!stored) return [];
					const { contributor_id, ...rest } = stored;
					return [
						{
							...rest,
							exponent: row.exponent,
							left_count: row.left_count,
							right_count: row.right_count,
							username: names.get(contributor_id) ?? ''
						}
					];
				});
			}
		);
	const rows = total > (page - 1) * PAGE_SIZE ? await loadRows() : [];

	// The references of the rows that come from the multigrade table, numbered
	// as on the References page: by their place in the list of all references.
	type RowReference = { id: number; number: number; title: string; role: 'tool' | 'source' };
	const ownIds = rows.filter((row) => row.category_id === null).map((row) => row.id);
	// A page without rows of the multigrade table has no references to look up,
	// and asks the cache for nothing.
	const resources = !ownIds.length
		? ({} as Record<string, RowReference[]>)
		: await cached(
				`multigrade-references:${signed ? 'signed:' : ''}${picked.join('.')}:${shape?.join('.') ?? ''}:${page}`,
				async () => {
					const byRow: Record<string, RowReference[]> = {};
					const all = await createQueryCache(
						platform,
						url.origin,
						'references'
					)('reference-ids', () =>
						db.prepare('SELECT id FROM resources ORDER BY id ASC').all<{ id: number }>()
					);
					const numbers = new Map(all.results.map((reference, index) => [reference.id, index + 1]));
					for (let start = 0; start < ownIds.length; start += 90) {
						const chunk = ownIds.slice(start, start + 90);
						const linked = await db
							.prepare(
								`SELECT x.multigrade_id AS row_id, r.id, r.title, x.role
						 FROM multigrade_resources x JOIN resources r ON r.id = x.resource_id
						 WHERE x.multigrade_id IN (${chunk.map(() => '?').join(', ')})
						 ORDER BY CASE x.role WHEN 'tool' THEN 0 ELSE 1 END, x.rowid DESC`
							)
							.bind(...chunk)
							.all<{ row_id: string; id: number; title: string; role: 'tool' | 'source' }>();
						for (const { row_id, id, title, role } of linked.results) {
							(byRow[row_id] ??= []).push({ id, number: numbers.get(id) ?? id, title, role });
						}
					}
					return byRow;
				}
			);

	// A selection is a page of its own for search engines when it is a system the
	// archive has solutions of: exactly its powers (those that hold as written),
	// alone or with one of its shapes. There are a hundred or so of these, and the
	// sitemap lists them. Every other combination, a million of them, is a view.
	const indexable =
		!signed &&
		picked.length >= 2 &&
		page === 1 &&
		!largestFirst &&
		indexableSelections(groups).has(selectionKey(picked, shape));

	return {
		...empty,
		indexable,
		// The selections that are pages of their own: the page writes an address
		// for these and for no other.
		pages: [...indexableSelections(groups)],
		shape,
		// The infinite families that hold for all the picked powers (migration 0089).
		parameterizations:
			picked.length >= 2 && !nothing
				? await researchCached(
						`parameterizations/${signed ? 'signed:' : ''}${picked.join('.')}:${shape?.join('.') ?? ''}`,
						() =>
							familiesForPowers(
								db,
								picked,
								shape,
								familyShapes,
								() => researchCached('parameterizations/all', () => allFamilies(db, false)),
								signed
							)
					)
				: [],
		gridGrades,
		powers,
		counts,
		grid,
		notation: picked.length ? null : NOTATION,
		readout:
			picked.length >= 2
				? katex.renderToString(
						withSigns(
							multigradeEquationTex(
								shape,
								writtenSets(shape ? perShape.get(shape.join(',')) : undefined, picked)
							)
						)
					)
				: '',
		// The heading of the page, like that of a category: the shape as
		// ((k=1,2,3), 4, 4) and then the equation, with the powers as picked: every
		// solution listed holds for each of them as written.
		heading:
			picked.length >= 2
				? (() => {
						const powers = picked.join(',');
						const label = shape ? `((k=${powers}),\\,${shape[0]},\\,${shape[1]})` : `(k=${powers})`;
						const equation = withSigns(
							multigradeEquationTex(shape, [picked.join(',')]).split(',\\quad ')[0]
						);
						return katex.renderToString(`${label}\\quad ${equation}`);
					})()
				: '',
		columns,
		rows: rows.map((row) => ({
			...row,
			signed_terms: row.signed_terms ?? foundSigns(row),
			path: row.category_id ? `${powerPath(row.exponent)}${row.category_id}/` : null,
			resources: resources[row.id] ?? []
		})),
		total
	};
};
