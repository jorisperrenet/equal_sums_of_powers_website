// Reading parameterizations (migrations 0089 to 0091): research pages with a
// grade and the shapes they land in. Their text is typeset and stored like
// that of every research page (src/lib/server/rendering.ts).
import type { D1Database } from '@cloudflare/workers-types';
import { renderMarkdown, renderTitle, titleText } from '$lib/markdown';
import { RENDER_VERSION } from '$lib/render-core';
import { loadCategoryPaths, renderedPage } from '$lib/server/rendering';
import {
	lightTitleHtml,
	parsePowers,
	parseSigned,
	powersWritten,
	storePowers,
	type Family,
	type Grade,
	type ShapeEntry
} from '$lib/parameterization';

// Typesetting costs CPU time, so one request typesets at most this many pages
// that have no stored rendering yet; the others link to their page.
const TYPESET_PER_REQUEST = 12;
export const PENDING_FAMILIES_LIMIT = 50;

type Context = { waitUntil(promise: Promise<unknown>): void } | undefined;

type FamilyRow = {
	id: number;
	slug: string;
	state: Family['state'];
	grade: Grade;
	revision_id: number;
	title: string;
	shapes: string | null;
};

const COLUMNS = `p.id, p.slug, p.state, pp.grade, r.id AS revision_id, r.title,
	(SELECT group_concat(s2.powers || '|' || s2.left_count || '|' || s2.right_count, ';')
	 FROM parameterization_shapes s2 WHERE s2.post_id = p.id AND s2.finite = 0) AS shapes`;
// Everywhere but on the page of the family itself only the shapes count that
// the family reaches infinitely often (finite = 0, migration 0009): a shape
// reached at a few parameter values is a handful of solutions, not a family
// of them, and marks no cell and lists the family nowhere.
const TABLES = `post_parameterizations pp
	JOIN posts p ON p.id = pp.post_id
	JOIN post_revisions r ON r.id = p.current_revision_id`;
// The longest example, as stored, that is typeset beside a family in a list.
const EXAMPLE_LIMIT = 600;
// Parametric families first, then in the order they were added.
const ORDER = `ORDER BY pp.grade DESC, p.id`;

function shapesOf(stored: string | null) {
	return (stored ?? '')
		.split(';')
		.filter(Boolean)
		.map((shape) => {
			const [powers, left, right] = shape.split('|');
			const signed = parseSigned(powers);
			return {
				powers: parsePowers(powers),
				...(signed.length ? { signed } : {}),
				left: Number(left),
				right: Number(right)
			};
		})
		.sort(
			(a, b) =>
				a.left + a.right - (b.left + b.right) ||
				a.left - b.left ||
				a.powers.length - b.powers.length
		);
}

function listed(row: FamilyRow): Family {
	return {
		id: row.id,
		slug: row.slug,
		title: titleText(row.title),
		titleHtml: lightTitleHtml(row.title) ?? renderTitle(row.title),
		grade: row.grade,
		state: row.state,
		shapes: shapesOf(row.shapes),
		html: null
	};
}

const rowsOf = async <Row>(query: Promise<{ results: Row[] }>) => (await query).results;

// The families with the typeset text of their pages: the stored renderings in
// one read, and a few pages typeset now where there is none yet.
async function withText(
	db: D1Database,
	context: Context,
	rows: FamilyRow[],
	cachedPaths?: () => ReturnType<typeof loadCategoryPaths>
): Promise<Family[]> {
	if (!rows.length) return [];
	const marks = rows.map(() => '?').join(', ');
	const stored = await rowsOf(
		db
			.prepare(
				`SELECT revision_id, part, chunk FROM post_renderings
				 WHERE revision_id IN (${marks}) AND version = ? AND part IN ('html', 'sources')
				 ORDER BY revision_id, part, seq`
			)
			.bind(...rows.map((row) => row.revision_id), RENDER_VERSION)
			.all<{ revision_id: number; part: 'html' | 'sources'; chunk: string }>()
	);
	const text = new Map<number, { html: string; sources: string }>();
	for (const piece of stored) {
		const entry = text.get(piece.revision_id) ?? { html: '', sources: '' };
		entry[piece.part] += piece.chunk;
		text.set(piece.revision_id, entry);
	}
	// Read once however many of the families are typeset in this request.
	let loaded: ReturnType<typeof loadCategoryPaths> | undefined;
	const paths = () => (loaded ??= (cachedPaths ?? (() => loadCategoryPaths(db)))());
	let budget = TYPESET_PER_REQUEST;
	const families: Family[] = [];
	for (const row of rows) {
		let entry = text.get(row.revision_id);
		if (!entry?.html && budget > 0) {
			budget -= 1;
			const revision = await db
				.prepare('SELECT id, body, sources, further FROM post_revisions WHERE id = ?')
				.bind(row.revision_id)
				.first<{ id: number; body: string; sources: string; further: string }>();
			if (revision) {
				const page = await renderedPage(db, context, revision, paths);
				entry = { html: page.html, sources: page.sourcesHtml };
			}
		}
		families.push({
			...listed(row),
			html: entry?.html
				? `${entry.html}${entry.sources ? `<p><strong>Sources.</strong></p>${entry.sources}` : ''}`
				: null
		});
	}
	return families;
}

// Adds to each family how it gives the shape with these numbers of terms: the
// text of that shape and its example, written for one power when the page is
// about one power.
async function withShapeText(
	db: D1Database,
	families: Family[],
	left: number,
	right: number,
	powersLike: string,
	power: number | null,
	keep?: (powers: string) => boolean
): Promise<Family[]> {
	if (!families.length) return families;
	const rows = await rowsOf(
		db
			.prepare(
				`SELECT post_id AS id, powers, example_left, example_right, note
				 FROM parameterization_shapes
				 WHERE left_count = ? AND right_count = ? AND powers LIKE ? AND finite = 0
				 ORDER BY length(powers) DESC`
			)
			.bind(left, right, powersLike)
			.all<{
				id: number;
				powers: string;
				example_left: string | null;
				example_right: string | null;
				note: string;
			}>()
	);
	// Per family the shape with the fewest powers: the one closest to the page.
	const byFamily = new Map(
		rows.filter((row) => !keep || keep(row.powers)).map((row) => [row.id, row])
	);
	return families.map((family) => {
		const row = byFamily.get(family.id);
		if (!row) return family;
		const parts: string[] = [];
		if (row.note.trim()) parts.push(row.note.trim());
		// An example with terms of hundreds of digits is left to the family's own
		// page: typesetting one takes seconds and adds tens of kilobytes here.
		if (
			row.example_left &&
			row.example_right &&
			row.example_left.length + row.example_right.length <= EXAMPLE_LIMIT
		) {
			const exponent = power ?? 'k';
			const side = (terms: string) =>
				(JSON.parse(terms) as string[]).map((term) => `${term}^{${exponent}}`).join('+');
			parts.push(
				`For example $${side(row.example_left)}=${side(row.example_right)}$${
					power === null
						? ` for $k=${powersWritten({ powers: parsePowers(row.powers), signed: parseSigned(row.powers) }, 'tex')}$`
						: ''
				}.`
			);
		}
		return parts.length ? { ...family, hereHtml: renderMarkdown(parts.join('\n\n')).html } : family;
	});
}

// The families of a category (k, m, n): every shape with m against n terms
// whose powers include k.
export async function familiesForCategory(
	db: D1Database,
	context: Context,
	category: { exponent: number; left_count: number; right_count: number }
): Promise<Family[]> {
	const [left, right] = [category.left_count, category.right_count].sort((a, b) => a - b);
	const like = `%,${category.exponent},%`;
	const rows = await rowsOf(
		db
			.prepare(
				`SELECT ${COLUMNS} FROM ${TABLES}
				 WHERE p.state = 'published' AND p.id IN (
				   SELECT s.post_id FROM parameterization_shapes s
				   WHERE s.left_count = ? AND s.right_count = ? AND s.powers LIKE ?
				     AND s.finite = 0)
				 ${ORDER}`
			)
			.bind(left, right, like)
			.all<FamilyRow>()
	);
	// The texts are not sent with the page: with twenty families they weigh
	// megabytes. The box fetches the text of a family when it is opened
	// (familyText below).
	void context;
	return withShapeText(db, rows.map(listed), left, right, like, category.exponent);
}

// The families that hold for all the picked powers, with the given numbers of
// terms when a shape is picked. Without a shape they are listed by name only.
// Whether a stored list of powers, ",1s,2,4,6,", holds every picked power as
// written: what `powers LIKE '%,2,%'` asks for each of them.
function holdsAll(stored: string, picked: number[], signed = false) {
	const tokens = stored.split(',');
	return picked.every(
		(power) => tokens.includes(String(power)) || (signed && tokens.includes(`${power}s`))
	);
}

// `shapes` is the list of every published shape (loadStepRows) and `all` the
// list of every published family (allFamilies), both of which a caller keeps
// in its cache: the Multigrade page has a million possible picks, and with
// the lists none of them reads the tables of shapes and families again.
export async function familiesForPowers(
	db: D1Database,
	powers: number[],
	shape: [number, number] | null,
	shapes: StepRows['shapes'],
	all: () => Promise<Family[]>,
	signed = false
): Promise<Family[]> {
	if (!powers.length) return [];
	const [left, right] = shape ? [...shape].sort((a, b) => a - b) : [0, 0];
	const posts = new Set(
		shapes
			.filter(
				(row) =>
					holdsAll(row.powers, powers, signed) && (!shape || (row.a === left && row.b === right))
			)
			.map((row) => Number(row.post_id))
	);
	if (!posts.size) return [];
	// The list is in the order of the lists of families: parametric ones first.
	const families = (await all()).filter((family) => posts.has(family.id)).slice(0, 200);
	if (!shape) return families;
	// One pattern suffices for choosing the example of each family: the
	// families were already matched on every picked power.
	// With signs allowed the largest picked power may be a signed one: its
	// shapes are then matched in full here rather than by one pattern.
	return withShapeText(
		db,
		families,
		left,
		right,
		signed ? '%' : `%,${powers[powers.length - 1]},%`,
		null,
		signed ? (stored) => holdsAll(stored, powers, true) : undefined
	);
}

// For the grid of a power: the best grade known for each pair of numbers of
// terms, keyed "left,right" with left <= right.
export async function gradesForPower(
	db: D1Database,
	exponent: number
): Promise<Record<string, Grade>> {
	const rows = await rowsOf(
		db
			.prepare(
				`SELECT s.left_count AS a, s.right_count AS b, MAX(pp.grade) AS grade
				 FROM parameterization_shapes s
				 JOIN post_parameterizations pp ON pp.post_id = s.post_id
				 JOIN posts p ON p.id = s.post_id
				 WHERE p.state = 'published' AND s.powers LIKE ? AND s.finite = 0
				 GROUP BY s.left_count, s.right_count`
			)
			.bind(`%,${exponent},%`)
			.all<{ a: number; b: number; grade: Grade }>()
	);
	return Object.fromEntries(rows.map((row) => [`${row.a},${row.b}`, row.grade]));
}

// Every family by name: the published ones, and for an editor the others too.
export async function allFamilies(db: D1Database, everyState: boolean): Promise<Family[]> {
	const rows = await rowsOf(
		db
			.prepare(
				`SELECT ${COLUMNS} FROM ${TABLES}
				 ${everyState ? '' : "WHERE p.state = 'published'"}
				 ${ORDER}`
			)
			.all<FamilyRow>()
	);
	// A page all of whose shapes are reached finitely often gives no infinite
	// family: it is not in the list. An editor still sees it, to put it right.
	return rows.map(listed).filter((family) => everyState || family.shapes.length);
}

// What makes a research page a parameterization, or null for any other page.
export async function parameterizationOf(
	db: D1Database,
	postId: number
): Promise<{ grade: Grade; shapes: ShapeEntry[] } | null> {
	const row = await db
		.prepare('SELECT grade FROM post_parameterizations WHERE post_id = ?')
		.bind(postId)
		.first<{ grade: Grade }>();
	if (!row) return null;
	const shapes = await db
		.prepare(
			`SELECT powers, left_count, right_count, example_left, example_right, note, finite
			 FROM parameterization_shapes WHERE post_id = ?
			 ORDER BY finite, left_count + right_count, left_count, length(powers), powers`
		)
		.bind(postId)
		.all<{
			powers: string;
			left_count: number;
			right_count: number;
			example_left: string | null;
			example_right: string | null;
			note: string;
			finite: number;
		}>();
	return {
		grade: row.grade,
		shapes: shapes.results.map((shape) => ({
			powers: parsePowers(shape.powers),
			...(parseSigned(shape.powers).length ? { signed: parseSigned(shape.powers) } : {}),
			left: shape.left_count,
			right: shape.right_count,
			exampleLeft: shape.example_left ? (JSON.parse(shape.example_left) as string[]) : [],
			exampleRight: shape.example_right ? (JSON.parse(shape.example_right) as string[]) : [],
			note: shape.note,
			...(shape.finite ? { finite: true } : {})
		}))
	};
}

// Makes the page a parameterization with this grade and exactly these shapes.
export async function saveParameterization(
	db: D1Database,
	postId: number,
	grade: Grade,
	shapes: ShapeEntry[]
): Promise<void> {
	const insert = db.prepare(
		`INSERT INTO parameterization_shapes
		 (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
		 VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
	);
	await db.batch([
		db
			.prepare(
				`INSERT INTO post_parameterizations (post_id, grade) VALUES (?, ?)
				 ON CONFLICT (post_id) DO UPDATE SET grade = excluded.grade`
			)
			.bind(postId, grade),
		db.prepare('DELETE FROM parameterization_shapes WHERE post_id = ?').bind(postId),
		...shapes.map((shape) =>
			insert.bind(
				postId,
				storePowers(shape.powers, shape.signed),
				shape.left,
				shape.right,
				JSON.stringify(shape.exampleLeft),
				JSON.stringify(shape.exampleRight),
				shape.note,
				shape.finite ? 1 : 0
			)
		)
	]);
}

// The page is an ordinary research note again.
export async function removeParameterization(db: D1Database, postId: number): Promise<void> {
	await db.batch([
		db.prepare('DELETE FROM parameterization_shapes WHERE post_id = ?').bind(postId),
		db.prepare('DELETE FROM post_parameterizations WHERE post_id = ?').bind(postId)
	]);
}

// The overview of what is known per power k and total number of terms r = m + n,
// after the figure in Vepir's Math.SE question 5158923:
//   'family'    a parametric family is recorded for some split of r terms;
//   'elliptic'  only families on elliptic curves are;
//   'known'     the archive has solutions but no family;
//   'none'      no solution is recorded;
//   'excluded'  r < k, where the Lander–Parkin–Selfridge conjecture expects
//               none, or r = 3, which is Fermat's last theorem.
// A cell is about all splits of r terms together; a family in one split says
// nothing about the others.
//   '... derived'  no family is recorded for these terms, but one follows from
//               a recorded family by splitting a term or adding a solution
//               (see reachBySteps).
//   'known derived'  no solution is recorded for these terms, but one follows
//               from recorded solutions by the same two steps.
export type BucketState =
	| 'family'
	| 'elliptic'
	| 'family derived'
	| 'elliptic derived'
	| 'known'
	| 'known derived'
	| 'none'
	| 'excluded';
export type BucketRow = { k: number; cells: { r: number; state: BucketState; count: number }[] };
export const BUCKET_POWERS = { from: 3, to: 20 };
export const BUCKET_TERMS = { from: 3, to: 20 };

export async function bucketGrid(db: D1Database): Promise<BucketRow[]> {
	const data = await stepData(db, null);
	const rows: BucketRow[] = [];
	for (let k = BUCKET_POWERS.from; k <= BUCKET_POWERS.to; k += 1) {
		const bases = data.bases.get(k) ?? [];
		const solved = data.solved.get(k) ?? [];
		// Per total number of terms: the families recorded, and what follows.
		const direct = new Map<number, { grade: Grade; posts: Set<number> }>();
		for (const base of bases) {
			const r = base.left + base.right;
			const entry = direct.get(r) ?? { grade: base.grade, posts: new Set<number>() };
			if (base.grade === 'family') entry.grade = 'family';
			entry.posts.add(base.post);
			direct.set(r, entry);
		}
		const derived = new Map<number, Grade>();
		for (const [key, entry] of reachBySteps(bases, solved)) {
			if (!entry.steps.length) continue;
			const [m, n] = key.split(',').map(Number);
			if (derived.get(m + n) !== 'family') derived.set(m + n, entry.grade);
		}
		// Totals with a recorded solution, and those that follow from them: a
		// split adds j - 1 terms, an added solution all of its terms.
		const known = new Set(solved.map(([p, q]) => p + q));
		const increments = [
			...solved.filter(([p]) => p === 1).map(([, q]) => q - 1),
			...solved.map(([p, q]) => p + q)
		];
		const follows = new Set<number>();
		let frontier = [...known];
		while (frontier.length) {
			const next: number[] = [];
			for (const r of frontier) {
				for (const more of increments) {
					const total = r + more;
					if (total > BUCKET_TERMS.to || known.has(total) || follows.has(total)) continue;
					follows.add(total);
					next.push(total);
				}
			}
			frontier = next;
		}
		const cells: BucketRow['cells'] = [];
		for (let r = BUCKET_TERMS.from; r <= BUCKET_TERMS.to; r += 1) {
			const family = direct.get(r);
			const split = derived.get(r);
			const state: BucketState = family
				? family.grade === 'elliptic' && split === 'family'
					? 'family derived'
					: family.grade
				: split
					? `${split} derived`
					: known.has(r)
						? 'known'
						: follows.has(r)
							? 'known derived'
							: r < k || r === 3
								? 'excluded'
								: 'none';
			cells.push({ r, state, count: family?.posts.size ?? 0 });
		}
		rows.push({ k, cells });
	}
	return rows;
}

// One cell of the overview, taken apart: every way of dividing its terms over
// the two sides (the shorter side first), with what is known for that division.
export type CellDivision = {
	left: number;
	right: number;
	state: 'family' | 'elliptic' | 'family derived' | 'elliptic derived' | 'known' | null;
	// Solutions of this power and division among the multigrades that have no
	// category: they hold for it, but are listed on the Multigrade page only.
	multigrade: boolean;
};

// The numbers of terms and powers of the multigrades without a category. The
// condition of a cell has no index, so asking for one cell reads the whole
// table: it is read once for all cells and kept by the caller.
export type MultigradeShape = { a: number; b: number; exponents: string };

export async function loadMultigradeShapes(db: D1Database): Promise<MultigradeShape[]> {
	return rowsOf(
		db
			.prepare(`SELECT DISTINCT left_count AS a, right_count AS b, exponents FROM multigrades`)
			.all<MultigradeShape>()
	);
}

export async function cellDivisions(
	db: D1Database,
	k: number,
	terms: number,
	rows: StepRows,
	shapes: MultigradeShape[]
): Promise<CellDivision[]> {
	const data = await stepData(db, k, rows);
	const multigrades = shapes.filter(
		(row) => row.a + row.b === terms && row.exponents.includes(`,${k},`)
	);
	const solved = data.solved.get(k) ?? [];
	const reached = reachBySteps(data.bases.get(k) ?? [], solved);
	const divisions: CellDivision[] = [];
	for (let left = 1; left <= terms - left; left += 1) {
		const right = terms - left;
		const entry = reached.get(`${left},${right}`);
		divisions.push({
			left,
			right,
			state: entry
				? entry.steps.length
					? `${entry.grade} derived`
					: entry.grade
				: solved.some(([p, q]) => p === left && q === right)
					? 'known'
					: null,
			multigrade: multigrades.some(
				(row) => Math.min(row.a, row.b) === left && Math.max(row.a, row.b) === right
			)
		});
	}
	return divisions;
}

// Families derived from a recorded one.
//
// Two steps turn a family for one power k into another family for that power:
//
//   split  a single solution c^k = d_1^k + ... + d_j^k: multiply every term of
//          the family by c and replace one term c·x by d_1·x, ..., d_j·x. That
//          side then has j - 1 more terms.
//   add    any single solution with p against q terms: add it, side by side,
//          to the family. The sides then have p and q more terms.
//
// So from the shapes that have a recorded family and the solutions of the
// archive, every shape reachable by such steps has infinitely many solutions
// too. It works for one power at a time: the single solution holds for the
// power k only.
const SIDE_LIMIT = 60;

// A step: a split with a solution of (k, 1, j), or the addition of a solution
// with p against q terms (p <= q).
type Step = { kind: 'split'; j: number } | { kind: 'add'; p: number; q: number };

type Reached = {
	grade: Grade;
	// The recorded family it starts from, and the steps taken (none for a shape
	// that has a family of its own).
	post: number;
	base: [number, number];
	steps: Step[];
};

// Every shape "m,n" (m <= n) reachable from the base shapes, each by the
// fewest steps; shapes from a parametric family win over elliptic ones.
export function reachBySteps(
	bases: { left: number; right: number; grade: Grade; post: number }[],
	solved: [number, number][]
): Map<string, Reached> {
	const reached = new Map<string, Reached>();
	// Splits first, so that where both give a shape the split is named.
	const moves: { step: Step; deltas: [number, number][] }[] = [];
	for (const [p, q] of solved) {
		if (p === 1 && q >= 2)
			moves.push({
				step: { kind: 'split', j: q },
				deltas: [
					[q - 1, 0],
					[0, q - 1]
				]
			});
	}
	for (const [p, q] of solved) {
		moves.push({
			step: { kind: 'add', p, q },
			deltas: [
				[p, q],
				[q, p]
			]
		});
	}
	// This runs for every shape reached against every move, a million times for
	// a power with many categories, so the shapes already reached are marked in
	// a table of numbers and nothing is allocated for a shape seen before.
	const width = SIDE_LIMIT + 1;
	const seen = new Uint8Array(width * width);
	for (const grade of ['family', 'elliptic'] as const) {
		let frontier: [number, number, Reached][] = [];
		for (const base of bases) {
			if (base.grade !== grade) continue;
			const key = `${base.left},${base.right}`;
			if (reached.has(key)) continue;
			const entry: Reached = { grade, post: base.post, base: [base.left, base.right], steps: [] };
			reached.set(key, entry);
			if (base.left <= SIDE_LIMIT && base.right <= SIDE_LIMIT) {
				seen[Math.min(base.left, base.right) * width + Math.max(base.left, base.right)] = 1;
			}
			frontier.push([base.left, base.right, entry]);
		}
		while (frontier.length) {
			const next: typeof frontier = [];
			for (const [left, right, from] of frontier) {
				for (const { step, deltas } of moves) {
					for (const delta of deltas) {
						const a = left + delta[0];
						const b = right + delta[1];
						const m = a < b ? a : b;
						const n = a < b ? b : a;
						if (n > SIDE_LIMIT) continue;
						if (seen[m * width + n]) continue;
						const key = `${m},${n}`;
						if (reached.has(key)) continue;
						seen[m * width + n] = 1;
						const entry: Reached = { ...from, steps: [...from.steps, step] };
						reached.set(key, entry);
						next.push([m, n, entry]);
					}
				}
			}
			frontier = next;
		}
	}
	return reached;
}

type StepData = {
	// Per power: the shapes with a family, and the shapes [p, q] (p <= q) of
	// which a single solution is at hand.
	bases: Map<number, { left: number; right: number; grade: Grade; post: number }[]>;
	solved: Map<number, [number, number][]>;
};

// What the steps start from, for every power at once: the shapes of the
// published families and the equality categories that have a solution. A page
// of one power needs only its own part, but reading the tables per power, or
// per category, cost a pass over both for every page; read once, the rows are
// kept by the caller (the pages keep them in the query cache) and sorted out
// in memory.
export type StepRows = {
	shapes: { post_id: number; powers: string; a: number; b: number; grade: Grade }[];
	categories: { k: number; a: number; b: number }[];
};

export async function loadStepRows(db: D1Database): Promise<StepRows> {
	const [shapes, categories] = await Promise.all([
		rowsOf(
			db
				.prepare(
					`SELECT s.post_id, s.powers, s.left_count AS a, s.right_count AS b, pp.grade
					 FROM parameterization_shapes s
					 JOIN post_parameterizations pp ON pp.post_id = s.post_id
					 JOIN posts p ON p.id = s.post_id
					 WHERE p.state = 'published' AND s.finite = 0`
				)
				.all<StepRows['shapes'][number]>()
		),
		rowsOf(
			db
				.prepare(
					`SELECT exponent AS k, left_count AS a, right_count AS b FROM categories
					 WHERE format = 'equality' AND submission_count > 0
					   AND id = exponent || '-' || left_count || '-' || right_count`
				)
				.all<StepRows['categories'][number]>()
		)
	]);
	return { shapes, categories };
}

async function stepData(db: D1Database, power: number | null, rows?: StepRows): Promise<StepData> {
	const { shapes, categories: everyCategory } = rows ?? (await loadStepRows(db));
	const categories =
		power === null ? everyCategory : everyCategory.filter((row) => row.k === power);
	const bases: StepData['bases'] = new Map();
	const solved: StepData['solved'] = new Map();
	const seen = new Set<string>();
	const addSolved = (k: number, a: number, b: number) => {
		const [p, q] = a <= b ? [a, b] : [b, a];
		if (seen.has(`${k},${p},${q}`)) return;
		seen.add(`${k},${p},${q}`);
		solved.set(k, [...(solved.get(k) ?? []), [p, q]]);
	};
	for (const shape of shapes) {
		// A power that holds only with signs gives no solution of that power.
		const signed = parseSigned(shape.powers);
		for (const k of parsePowers(shape.powers)) {
			if (signed.includes(k) || (power !== null && k !== power)) continue;
			bases.set(k, [
				...(bases.get(k) ?? []),
				{ left: shape.a, right: shape.b, grade: shape.grade, post: shape.post_id }
			]);
			// A family is itself a source of single solutions.
			addSolved(k, shape.a, shape.b);
		}
	}
	for (const row of categories) addSolved(row.k, row.a, row.b);
	for (const list of solved.values())
		list.sort((x, y) => x[0] + x[1] - (y[0] + y[1]) || x[0] - y[0]);
	return { bases, solved };
}

// What the box of a category says when the category has no family of its own
// but one follows from a recorded family: that family and, per step, the
// solution used.
export type DerivedFamily = {
	grade: Grade;
	slug: string;
	titleHtml: string;
	base: [number, number];
	steps: { kind: 'split' | 'add'; left: string[]; right: string[] }[];
};

// One solution of the power k with p against q terms: the smallest in the
// archive, else the example of a family of that shape.
async function singleSolution(db: D1Database, k: number, p: number, q: number) {
	const row =
		(await db
			.prepare(
				`SELECT left_terms AS a, right_terms AS b FROM submissions
				 WHERE category_id = ? ORDER BY max_term LIMIT 1`
			)
			.bind(`${k}-${p}-${q}`)
			.first<{ a: string; b: string }>()) ??
		(await db
			.prepare(
				`SELECT s.example_left AS a, s.example_right AS b
				 FROM parameterization_shapes s JOIN posts p ON p.id = s.post_id
				 WHERE p.state = 'published' AND s.left_count = ? AND s.right_count = ?
				   AND s.powers LIKE ? AND s.example_left IS NOT NULL
				 ORDER BY length(s.example_left) + length(s.example_right) LIMIT 1`
			)
			.bind(p, q, `%,${k},%`)
			.first<{ a: string; b: string }>());
	if (!row) return null;
	const a = (JSON.parse(row.a) as (string | number)[]).map(String);
	const b = (JSON.parse(row.b) as (string | number)[]).map(String);
	// The shorter side first, as in the names of the categories.
	return a.length <= b.length ? { left: a, right: b } : { left: b, right: a };
}

export async function derivedFamilyForCategory(
	db: D1Database,
	category: { exponent: number; left_count: number; right_count: number },
	rows?: StepRows
): Promise<DerivedFamily | null> {
	const k = category.exponent;
	const [left, right] = [category.left_count, category.right_count].sort((a, b) => a - b);
	const data = await stepData(db, k, rows);
	const found = reachBySteps(data.bases.get(k) ?? [], data.solved.get(k) ?? []).get(
		`${left},${right}`
	);
	if (!found || !found.steps.length) return null;
	const post = await db
		.prepare(
			`SELECT p.slug, r.title FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
			 WHERE p.id = ?`
		)
		.bind(found.post)
		.first<{ slug: string; title: string }>();
	if (!post) return null;
	const steps: DerivedFamily['steps'] = [];
	for (const step of found.steps) {
		const solution =
			step.kind === 'split'
				? await singleSolution(db, k, 1, step.j)
				: await singleSolution(db, k, step.p, step.q);
		if (!solution) return null;
		steps.push({ kind: step.kind, ...solution });
	}
	return {
		grade: found.grade,
		slug: post.slug,
		titleHtml: renderTitle(post.title),
		base: found.base,
		steps
	};
}

// For the grid of a power: like gradesForPower, with the shapes that follow
// from a recorded family marked "family derived" or "elliptic derived".
export async function gradesWithDerivedForPower(
	db: D1Database,
	exponent: number,
	rows?: StepRows
): Promise<Record<string, string>> {
	const data = await stepData(db, exponent, rows);
	const reached = reachBySteps(data.bases.get(exponent) ?? [], data.solved.get(exponent) ?? []);
	return Object.fromEntries(
		[...reached].map(([key, entry]) => [
			key,
			entry.steps.length ? `${entry.grade} derived` : entry.grade
		])
	);
}

// The numbers of terms for which a family gives solutions of this power, with
// the best grade, keyed "left,right". The grid of the power gives each a cell
// even where the site has no category, so that those families can be found
// there. A family for several powers counts for each of them: a solution of
// k = 2, 4, 6, 8 with six against six terms is a solution of (8, 6, 6). A
// power that holds only with signs is not counted, and neither is a shape the
// family reaches finitely often (they are not among `stepShapes`).
export function ownShapesForPower(
	stepShapes: StepRows['shapes'],
	exponent: number
): Record<string, Grade> {
	const shapes: Record<string, Grade> = {};
	for (const row of stepShapes) {
		if (!row.powers.includes(`,${exponent},`)) continue;
		const key = `${row.a},${row.b}`;
		if (shapes[key] !== 'family') shapes[key] = row.grade;
	}
	return shapes;
}

// For the grid of the Multigrade page: the best grade known for each pair of
// numbers of terms among the families that hold for all the picked powers,
// keyed "left,right" with left <= right.
export function gradesForPowers(
	shapes: StepRows['shapes'],
	powers: number[],
	signed = false
): Record<string, Grade> {
	const grades: Record<string, Grade> = {};
	if (!powers.length) return grades;
	for (const row of shapes) {
		if (!holdsAll(row.powers, powers, signed)) continue;
		const key = `${row.a},${row.b}`;
		// The best grade of the cell, as MAX(grade) gave it.
		if (!grades[key] || row.grade > grades[key]) grades[key] = row.grade;
	}
	return grades;
}

// The typeset text of one published family, for the box that opens it in place.
export async function familyText(
	db: D1Database,
	context: Context,
	slug: string,
	cachedPaths?: () => ReturnType<typeof loadCategoryPaths>
): Promise<string | null> {
	const rows = await rowsOf(
		db
			.prepare(`SELECT ${COLUMNS} FROM ${TABLES} WHERE p.slug = ? AND p.state = 'published'`)
			.bind(slug)
			.all<FamilyRow>()
	);
	const [family] = await withText(db, context, rows, cachedPaths);
	return family?.html ?? null;
}
