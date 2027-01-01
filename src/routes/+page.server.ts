import { pack } from '$lib/packed';
import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { indexNow } from '$lib/server/indexnow';
import { notify } from '$lib/server/notify';
import {
	ELLIPTIC_FAMILY_CATEGORY,
	EQUAL_TERMS_FAMILY,
	ellipticFamilies,
	formatFamilies
} from '$lib/elliptic-family';
import { categoryCondition } from '$lib/category-conditions';
import { categorySearchDescription, categorySearchTitle } from '$lib/category-seo';
import { identityKey } from '$lib/identity';
import { createQueryCache } from '$lib/server/cache';
import { contributorNames } from '$lib/server/contributors';
import { matchMultigrade } from '$lib/server/multigrade-submission';
import { categoryEdges } from '$lib/multigrade-limits';
import { loadPowers, powerOfCategory } from '$lib/server/power-version';
import { validateHttpUrl, validateUsername } from '$lib/server/validation';
import { loadCategoryClaims } from '$lib/server/search-claims';
import {
	REFERENCE_LINK_ORDER,
	foldReferences,
	type ReferenceLink,
	type RowReferences
} from '$lib/row-references';
import { loadPostsForCategory } from '$lib/server/research';
import {
	derivedFamilyForCategory,
	ownShapesForPower,
	loadStepRows,
	familiesForCategory,
	gradesWithDerivedForPower,
	type DerivedFamily
} from '$lib/server/parameterizations';
import { parsePowers, parseSigned, shapeLabel, type Family } from '$lib/parameterization';
import { AUTO_CATEGORY } from '$lib/auto-category';
import { categoryEquationTex, categoryLabelTex } from '$lib/category-tex';
import { matchCategories, shapeOf, type CategoryMatch } from '$lib/server/auto-category';
import { bookkeepingIsDeferrable, deferredBookkeeping } from '$lib/server/bookkeeping';
import { parseAndVerify, type CategoryShape } from '$lib/server/equations';
import {
	alsoExponents,
	isAlsoToken,
	liftLine,
	resolveSignedLine,
	serializeAlso,
	splitSignedLine,
	type GivenSigns
} from '$lib/multigrade';
import { splitPowers, storedEntries, writePowers } from '$lib/signed-powers';
import { TARGET_MAX, TARGET_MIN } from '$lib/target-range';
import { maxTermKey, serializeTerms, storedTimestamp } from '$lib/terms';
import type { D1Database } from '@cloudflare/workers-types';
import katex from 'katex';

// The formulas of the welcome panel, which explains the notation.
const inline = (tex: string) => katex.renderToString(tex);
const notationFormulas = {
	equalLabel: inline('(k,a,b)'),
	equalEquation: inline('x_1^k+\\cdots+x_a^k=y_1^k+\\cdots+y_b^k'),
	targetLabel: inline('(k,m;\\,N)'),
	targetEquation: inline('x_1^k+\\cdots+x_m^k=N'),
	targetRange: inline(`${TARGET_MIN}\\le N\\le${TARGET_MAX}`),
	aLeB: inline('a\\le b')
};

// Categories the home page links to by name (What's new and the news table).
const HOME_PAGE_CATEGORIES = new Set([
	'3-3-n',
	'4-1-4',
	'5-1-5',
	'5-2-4',
	'6-1-6',
	'7-1-7',
	'8-1-8',
	'9-1-9'
]);

type CategoryRow = CategoryShape & {
	notation: string | null;
	/** What the category accepts, when it does not take every known solution. */
	note: string | null;
	submission_count: number;
};

// One selectable lower exponent of a category: "2", or "1s" when it holds only with signs.
type AlsoOption = { token: string; exponent: number; signed: boolean; solution_count: number };
// The ?also= value that shows the column without filtering.
const ALSO_ALL = 'all';

type SubmissionRow = {
	id: string;
	category_id: string;
	username: string;
	left_terms: string;
	right_terms: string;
	// Free-text tool description, shown when the row has no tool reference.
	tool_name: string | null;
	created_at: string;
	date_note: string | null;
	family_k: string | null;
	also_exponents: string | null;
} & RowReferences;

// A row as the queries return it: once per reference link, before folding.
type JoinedRow<T> = Omit<T, keyof RowReferences> & ReferenceLink;

type RecentSubmissionRow = SubmissionRow & {
	exponent: number;
	left_count: number;
	right_count: number;
	format: 'equality' | 'near_miss' | 'target';
	notation: string | null;
	// For a multigrade without a category: its shape as written, ((k=2,3), 2, 4),
	// and its place on the Multigrade page.
	multigrade?: { label: string; href: string };
};

type PageStart = {
	k: number | string | null;
	max_term: number | string;
	discovered_at: string;
	id: string;
};

type ResourceRow = {
	id: number;
	title: string;
	url: string;
};

type TargetCoverageRow = {
	n: number;
	solution_count: number;
};

type FamilyRow = {
	k: string;
	solution_count: number;
	smallest_e: string;
};

// max_term holds an integer, or 'LLL:digits' once it exceeds 2^53 (migration 0030).
function maxTermDigits(value: number | string) {
	return typeof value === 'number' ? value.toString() : value.slice(value.indexOf(':') + 1);
}

// Families sort by their first k, and the equal-terms family comes last.
function familyValue(k: string) {
	if (k.startsWith(EQUAL_TERMS_FAMILY)) return Infinity;
	const [n, m = '1'] = k.split(',')[0].split('/');
	return Number(n) / Number(m);
}

function categoryPath(category: Pick<CategoryRow, 'id' | 'exponent'>) {
	return `/${category.exponent}${category.exponent === 1 ? 'st' : category.exponent === 2 ? 'nd' : category.exponent === 3 ? 'rd' : 'th'}-powers/${category.id}/`;
}

function powerName(exponent: number, capitalized = true) {
	const names: Record<number, string> = {
		1: 'first',
		2: 'second',
		3: 'third',
		4: 'fourth',
		5: 'fifth',
		6: 'sixth',
		7: 'seventh',
		8: 'eighth',
		9: 'ninth',
		10: 'tenth',
		11: 'eleventh',
		12: 'twelfth',
		13: 'thirteenth'
	};
	const name =
		names[exponent] ??
		`${exponent}${exponent === 1 ? 'st' : exponent === 2 ? 'nd' : exponent === 3 ? 'rd' : 'th'}`;
	return capitalized ? `${name[0].toUpperCase()}${name.slice(1)}` : name;
}

function categoryHeading(category: CategoryRow) {
	const featured: Record<string, string> = {
		'7-4-4': 'Equal Sums of Seventh Powers (4 vs 4)',
		'5-3-2-pm1': 'Fifth-Power Near Misses (3 vs 2, ±1)',
		'5-5-n': 'Fifth-Power Integer Targets',
		[ELLIPTIC_FAMILY_CATEGORY]: 'Fourth Powers (1 vs 4): Elliptic Families'
	};
	if (featured[category.id]) return featured[category.id];
	const power = powerName(category.exponent);
	const condition = categoryCondition(category.id);
	if (condition)
		return `Equal Sums of ${power} Powers (${category.left_count} vs ${category.right_count}), ${condition.phrase}`;
	if (category.format === 'target') return `${power}-Power Integer Targets`;
	if (category.format === 'near_miss')
		return `${power}-Power Near Misses (${category.left_count} vs ${category.right_count}, ±1)`;
	return `Equal Sums of ${power} Powers (${category.left_count} vs ${category.right_count})`;
}

// `submission_count` is maintained by triggers (migration 0023), so this reads
// one row per category instead of touching every submission on every request.
// A category page needs the categories of its own power only.
async function getCategories(db: D1Database, power?: number | null) {
	const result = await db
		.prepare(
			`SELECT c.id, c.exponent, c.left_count, c.right_count,
			 c.format, c.notation, c.note, c.submission_count
			 FROM categories c ${power ? `WHERE c.exponent = ${power}` : ''}`
		)
		.all<CategoryRow>();
	// Sorted here and not by the database, which has no index in this order and
	// would count every row a second time for sorting it: fewest terms first,
	// then the larger power, then the longer left side.
	return result.results.sort(
		(one, other) =>
			one.left_count + one.right_count - (other.left_count + other.right_count) ||
			other.exponent - one.exponent ||
			other.left_count - one.left_count
	);
}

// Numbers of terms without a category, opened from the grid of a power with
// ?shape=4,5: the page then shows the parameterizations known for them in the
// place of a category's table. Nothing can be sent in for such a shape.
type ViewedShape = {
	left: number;
	right: number;
	label: string;
	equation: string;
	families: Family[];
};

export const load: PageServerLoad = async ({ platform, url }) => {
	// A page of solutions. Building a page costs processor time in proportion
	// to its size, and 200 solutions ran into the limit of a Worker.
	const pageSize = 100;
	const db = platform?.env.DB;
	const legacyCategory = url.searchParams.get('category');
	const pathMatch = url.pathname.match(/^\/(?:\d+(?:st|nd|rd|th)-powers)\/([^/]+)\/?$/);
	if (url.pathname !== '/' && !pathMatch) error(404, 'Unknown power-sum category');
	const requested = pathMatch?.[1] ?? legacyCategory;
	const showRecent = url.searchParams.get('view') === 'recent' || !requested;
	if (url.pathname === '/' && url.searchParams.get('view') === 'recent') redirect(308, '/');
	if (!db) {
		return {
			categories: pack([] as CategoryRow[]),
			submissions: pack([] as SubmissionRow[]),
			coverage: null,
			researchPosts: [],
			parameterizations: [] as Family[],
			gridGrades: {} as Record<string, string>,
			familyShapes: {} as Record<string, string>,
			multigradeCounts: {} as Record<string, number>,
			viewedShape: null as ViewedShape | null,
			derivedFamily: null as DerivedFamily | null,
			recentResults: [],
			references: pack([] as ResourceRow[]),
			targetCoverage: pack([] as TargetCoverageRow[]),
			families: [] as FamilyRow[],
			familyFilter: null as string | null,
			alsoOptions: [] as AlsoOption[],
			alsoFilter: [] as string[],
			alsoShown: false,
			selectedCategory: '7-4-4',
			showRecent,
			notationFormulas: notationFormulas as typeof notationFormulas | null,
			page: 1,
			pageSize,
			sort: 'date' as const,
			selectedCount: 0,
			total: 0,
			heading: '',
			metaTitle: 'Equal Sums of Powers — Verified Identities & Search Results',
			metaDescription:
				'Explore a machine-verified archive of equal sums of like powers, near misses, and integer-target solutions with complete equations, methods, and search bounds.',
			canonicalPath: '/',
			canonicalUrl: 'https://powersums.jorisperrenet.com/',
			categoryPaths: {} as Record<string, string>,
			powers: [] as { exponent: number; path: string; total: number }[],
			noindex: false
		};
	}

	// Shared pieces (categories, references, the home lists) are cached apart
	// from each table page, so they stay warm across every URL of the site.
	// A category page is kept under the version of its power (migration 0082)
	// and reads that power's categories only; the home page shows the whole site.
	const power = powerOfCategory(requested);
	const cached = createQueryCache(platform, url.origin, power);
	// The home page lists no categories; the ones it links to are named by id.
	const categories = power
		? await cached(`categories/${power}`, () => getCategories(db, power))
		: [];
	if (requested && !categories.some((category) => category.id === requested)) {
		error(404, 'Unknown power-sum category');
	}
	const selectedCategory = categories.some((category) => category.id === requested)
		? requested!
		: categories.some((category) => category.id === '7-4-4')
			? '7-4-4'
			: (categories[0]?.id ?? '7-4-4');
	const selectedCount = Number(
		categories.find((category) => category.id === selectedCategory)?.submission_count ?? 0
	);
	const selectedCategoryRow = categories.find((category) => category.id === selectedCategory);
	const requestedSort = url.searchParams.get('sort');
	const sort =
		requestedSort === 'date' ? 'date' : selectedCategoryRow?.format === 'target' ? 'n' : 'highest';
	// ?order=reverse lists the rows of the chosen order from their other end: the
	// same index read backwards, so the end of a long table is one click away.
	const requestedOrder = url.searchParams.get('order');
	const reversed = requestedOrder === 'reverse';
	// The elliptic-curve families of (4, 1, 4), one row per k, read through the
	// partial index of migration 0030 so they never touch the rest of the category.
	// What the page reads does not wait for one another: each piece is asked for
	// as soon as its key is known and awaited where it is used. A page that is
	// in no cache yet (the first visit after a deploy, or in a data center that
	// has not served it) then takes a few round trips, not one per piece.
	const early = <T>(reading: Promise<T>): Promise<T> => {
		// A redirect or an error below may leave a reading unawaited.
		reading.catch(() => undefined);
		return reading;
	};
	const researchCached = createQueryCache(platform, url.origin, 'research');
	// The rows the steps between families start from, for all powers at once and
	// shared by every category page (src/lib/server/parameterizations.ts). Read
	// only when a result that needs them is missing from the cache, and then once.
	let steps: ReturnType<typeof loadStepRows> | undefined;
	const stepRows = () =>
		(steps ??= researchCached('parameterization-steps', () => loadStepRows(db)));
	const readAlso = (key: string, condition: string, bindings: string[]) =>
		cached(`also/${selectedCategory}${key}`, async () => {
			const result = await db
				.prepare(
					`SELECT also_exponents AS tokens, COUNT(*) AS solution_count
					 FROM submissions
					 WHERE category_id = ? ${condition} AND also_exponents IS NOT NULL
					 GROUP BY also_exponents`
				)
				.bind(selectedCategory, ...bindings)
				.all<{ tokens: string; solution_count: number }>();
			return result.results.map(({ tokens, solution_count }) => ({
				tokens: tokens.split(',').filter(Boolean),
				solution_count
			}));
		});
	const hasAlso = selectedCategoryRow?.format === 'equality' && !showRecent;
	// Without ?k the counts are those of the whole category.
	const alsoOfCategory =
		hasAlso && url.searchParams.get('k') === null ? early(readAlso('', '', [])) : null;
	const targetCoverageReading = early(
		selectedCategoryRow?.format === 'target'
			? cached(`coverage/${selectedCategory}`, () =>
					db
						.prepare(
							`SELECT n, solution_count FROM target_coverage
						 WHERE category_id = ? ORDER BY n ASC`
						)
						.bind(selectedCategory)
						.all<TargetCoverageRow>()
				)
			: Promise.resolve({ results: [] as TargetCoverageRow[] })
	);
	const claimsReading = showRecent
		? null
		: early(
				cached(`search-claims/${selectedCategory}`, () => loadCategoryClaims(db, selectedCategory))
			);
	// Only the references page shows citation counts; here the list feeds the
	// reference numbering and the datalist, so the counting subqueries are skipped.
	// The list is the same for every power and changes only with the references,
	// so it is kept under their own version (migration 0092), not this power's.
	const referencesReading = early(
		createQueryCache(
			platform,
			url.origin,
			'references'
		)('references', () =>
			db.prepare(`SELECT id, title, url FROM resources ORDER BY id ASC`).all<ResourceRow>()
		)
	);
	// One entry per power for the bar of powers. Its tab leads to the address of
	// the power, which goes on to that power's category with the most results.
	const powersReading = early(cached('powers', () => loadPowers(db)));
	// Research notes and open problems tagged with this category: they change
	// with the research pages.
	const researchPostsReading = early(
		showRecent
			? Promise.resolve([] as Awaited<ReturnType<typeof loadPostsForCategory>>)
			: researchCached(`category-posts/${selectedCategory}`, () =>
					loadPostsForCategory(db, selectedCategory)
				)
	);
	// The infinite families known for this category (migration 0089), and for
	// the grid which numbers of terms of this power have one.
	const parameterizationsReading = early(
		!showRecent && selectedCategoryRow?.format === 'equality'
			? researchCached(`parameterizations/${selectedCategory}`, () =>
					familiesForCategory(db, platform?.ctx, selectedCategoryRow)
				)
			: Promise.resolve([] as Family[])
	);
	// Both change with the research pages, like the posts of the category above.
	const gridGradesReading = early(
		!showRecent && power
			? researchCached(`parameterization-grades/${power}`, async () =>
					gradesWithDerivedForPower(db, power, await stepRows())
				)
			: Promise.resolve({} as Record<string, string>)
	);
	// The numbers of terms with a family that gives solutions of this power:
	// cells of the grid even without a category.
	const familyShapesReading = early(
		!showRecent && power
			? researchCached(`parameterization-own-shapes/${power}`, async () =>
					ownShapesForPower((await stepRows()).shapes, power)
				)
			: Promise.resolve({} as Record<string, string>)
	);
	// Solutions of this power stored on the Multigrade page, per numbers of
	// terms: they hold for lower powers too, and are solutions of this power
	// all the same. A cell without a category shows how many there are, so
	// that it does not look as if nothing were known there. From the counts
	// the Multigrade page keeps (a few rows), under that page's version.
	const multigradeCountsReading = early(
		!showRecent && power
			? createQueryCache(
					platform,
					url.origin,
					'multigrade'
				)(`multigrade-counts/${power}`, async () => {
					const rows = await db
						.prepare(
							`SELECT left_count AS a, right_count AS b, SUM(count) AS n
							 FROM multigrade_groups WHERE exponent = ? GROUP BY left_count, right_count`
						)
						.bind(power)
						.all<{ a: number; b: number; n: number }>()
						.then(
							(found) => found.results,
							() => []
						);
					return Object.fromEntries(rows.map((row) => [`${row.a},${row.b}`, row.n]));
				})
			: Promise.resolve({} as Record<string, number>)
	);
	// A family that follows from a recorded one, shown when the category has
	// none of its own.
	const derivedFamilyReading = early(
		!showRecent && selectedCategoryRow?.format === 'equality'
			? researchCached(`parameterization-derived/${selectedCategory}`, async () =>
					derivedFamilyForCategory(db, selectedCategoryRow, await stepRows())
				)
			: Promise.resolve(null)
	);
	const viewedShapeReading = early(
		(async (): Promise<ViewedShape | null> => {
			const asked = /^(\d{1,2}),(\d{1,2})$/.exec(url.searchParams.get('shape') ?? '');
			if (!asked || showRecent || !power) return null;
			const [left, right] = [Number(asked[1]), Number(asked[2])].sort((a, b) => a - b);
			if (left < 1 || right > 60) return null;
			if (
				categories.some(
					(category) =>
						category.format === 'equality' &&
						category.exponent === power &&
						category.left_count === left &&
						category.right_count === right
				)
			)
				return null;
			const shape = { exponent: power, left_count: left, right_count: right };
			const families = await researchCached(`parameterizations/${power}-${left}-${right}`, () =>
				familiesForCategory(db, platform?.ctx, shape)
			);
			if (!families.length) return null;
			return {
				left,
				right,
				label: katex.renderToString(categoryLabelTex(shape)),
				equation: katex.renderToString(categoryEquationTex(shape)),
				families
			};
		})()
	);
	const families =
		selectedCategory === ELLIPTIC_FAMILY_CATEGORY && !showRecent
			? await cached(`families/${selectedCategory}`, async () => {
					const result = await db
						.prepare(
							`SELECT family_k AS k, COUNT(*) AS solution_count, MIN(max_term) AS smallest
							 FROM submissions WHERE category_id = ? AND family_k IS NOT NULL
							 GROUP BY family_k`
						)
						.bind(selectedCategory)
						.all<{ k: string; solution_count: number; smallest: number | string }>();
					return result.results
						.map(({ k, solution_count, smallest }) => ({
							k,
							solution_count,
							smallest_e: maxTermDigits(smallest)
						}))
						.sort((left, right) => familyValue(left.k) - familyValue(right.k));
				})
			: [];
	// ?k=n/m or ?k=a=b lists one family; anything else is dropped.
	const requestedFamily = url.searchParams.get('k');
	const familyFilter = families.some((family) => family.k === requestedFamily)
		? requestedFamily
		: null;
	// A family filter is answered from the partial indexes of migration 0030.
	const [familyCondition, familyBindings] =
		familyFilter === null
			? ['', []]
			: ['AND family_k IS NOT NULL AND family_k = ?', [familyFilter]];
	const familyKey = familyFilter === null ? '' : `/k=${familyFilter}`;
	// The lower exponents for which identities of this category also hold
	// (src/lib/multigrade.ts), with the number of identities for each. They are
	// counted within the family when one is selected.
	const alsoGroups = hasAlso
		? await (familyFilter === null && alsoOfCategory
				? alsoOfCategory
				: readAlso(familyKey, familyCondition, familyBindings))
		: [];
	const alsoCounts = new Map<string, number>();
	for (const group of alsoGroups) {
		for (const token of group.tokens) {
			alsoCounts.set(token, (alsoCounts.get(token) ?? 0) + group.solution_count);
		}
	}
	const alsoOptions: AlsoOption[] = [...alsoCounts]
		.map(([token, solution_count]) => ({
			token,
			exponent: Number.parseInt(token, 10),
			signed: token.endsWith('s'),
			solution_count
		}))
		.sort(
			(left, right) => left.exponent - right.exponent || Number(left.signed) - Number(right.signed)
		);
	// ?also=2,6 keeps the identities that hold for all of those exponents too;
	// ?also=all shows the column without narrowing the list.
	const requestedAlso = url.searchParams.get('also');
	const alsoFilter =
		requestedAlso === null || requestedAlso === ALSO_ALL
			? []
			: alsoOptions
					.filter(({ token }) => requestedAlso.split(',').includes(token) && isAlsoToken(token))
					.map(({ token }) => token);
	const alsoParameter = alsoFilter.length
		? alsoFilter.join(',')
		: requestedAlso === ALSO_ALL && alsoOptions.length
			? ALSO_ALL
			: null;
	const filteredCount = alsoFilter.length
		? alsoGroups
				.filter((group) => alsoFilter.every((token) => group.tokens.includes(token)))
				.reduce((sum, group) => sum + group.solution_count, 0)
		: familyFilter === null
			? selectedCount
			: (families.find((family) => family.k === familyFilter)?.solution_count ?? 0);
	const requestedPage = Number.parseInt(url.searchParams.get('page') ?? '1', 10);
	const lastPage = Math.max(1, Math.ceil(filteredCount / pageSize));
	const page = Number.isSafeInteger(requestedPage)
		? Math.min(Math.max(requestedPage, 1), lastPage)
		: 1;
	if (selectedCategoryRow && requested) {
		const canonicalPath = categoryPath(selectedCategoryRow);
		const normalized = new URLSearchParams();
		if (familyFilter) normalized.set('k', familyFilter);
		if (alsoParameter) normalized.set('also', alsoParameter);
		if (requestedSort === 'date') normalized.set('sort', 'date');
		if (reversed) normalized.set('order', 'reverse');
		if (page > 1) normalized.set('page', String(page));
		// The comma of ?also=1,3 stays readable.
		const normalizedUrl = `${canonicalPath}${normalized.size ? `?${normalized.toString().replaceAll('%2C', ',')}` : ''}`;
		const invalidSort = requestedSort !== null && requestedSort !== 'date';
		const invalidPage =
			url.searchParams.has('page') && (url.searchParams.get('page') !== String(page) || page === 1);
		const invalidFamily = requestedFamily !== null && requestedFamily !== familyFilter;
		const invalidAlso = requestedAlso !== alsoParameter;
		if (
			legacyCategory ||
			url.pathname !== canonicalPath ||
			invalidSort ||
			(requestedOrder !== null && !reversed) ||
			invalidPage ||
			invalidFamily ||
			invalidAlso ||
			url.searchParams.has('view')
		) {
			redirect(308, normalizedUrl);
		}
	}
	// Each ordering matches an index on submissions exactly, including the id
	// tie-breaker, so only the requested page is read. An integer-target table
	// lists the solutions of one N from the smallest largest term up (the index
	// of migration 0056). `max_term` and the
	// canonical timestamps are maintained by triggers (migration 0023). The
	// page is selected from the bare table first so that joins run only for the
	// rows shown.
	const [up, down] = reversed ? ['DESC', 'ASC'] : ['ASC', 'DESC'];
	const submissionOrder = (prefix: string) =>
		sort === 'n'
			? `CAST(json_extract(${prefix}right_terms, '$[0]') AS INTEGER) ${up}, ${prefix}max_term ${up}, ${prefix}discovered_at ${up}, ${prefix}id ${up}`
			: sort === 'highest'
				? `${prefix}max_term ${up}, ${prefix}discovered_at ${up}, ${prefix}id ${up}`
				: `${prefix}discovered_at ${down}, ${prefix}id ${down}`;
	// Pages after the first of any other table start from a cached list of each
	// page's first sort key, so a deep page seeks straight to its rows instead of stepping over
	// every earlier one with OFFSET. Building the list reads the category's
	// index once per data version; every page of that version then costs about
	// as much as the first. Row values seek the plain-column indexes directly,
	// but SQLite cannot match one to the expression index behind N, so that
	// comparison is spelled out; it then scans only rows sharing the page's N.
	const leadingKey =
		sort === 'n'
			? "CAST(json_extract(right_terms, '$[0]') AS INTEGER)"
			: sort === 'highest'
				? 'max_term'
				: null;
	const startCondition =
		sort === 'n'
			? `${leadingKey} >= ? AND (${leadingKey} > ? OR (max_term, discovered_at, id) >= (?, ?, ?))`
			: sort === 'highest'
				? '(max_term, discovered_at, id) >= (?, ?, ?)'
				: '(discovered_at, id) <= (?, ?)';
	const startBindings = (start: PageStart) =>
		sort === 'n'
			? [start.k, start.k, start.max_term, start.discovered_at, start.id]
			: sort === 'highest'
				? [start.k, start.discovered_at, start.id]
				: [start.discovered_at, start.id];
	// The stored value is a list between commas, so each token is one LIKE.
	const filterCondition = `${familyCondition} ${alsoFilter.map(() => 'AND also_exponents LIKE ?').join(' ')}`;
	const filterBindings = [...familyBindings, ...alsoFilter.map((token) => `%,${token},%`)];
	const filterKey = `${familyKey}${alsoFilter.length ? `/also=${alsoFilter.join(',')}` : ''}`;
	const targetCoverage = await targetCoverageReading;
	// On an integer-target table in its own order, the place of any row follows
	// from the numbers of solutions per N, which the coverage table already
	// holds: the rows before a page are whole runs of smaller N plus part of
	// one run. So a page is found by seeking to that N and stepping over the
	// part, without reading the rows of the pages before it.
	const inOrderOfN = selectedCategoryRow?.format === 'target' && sort === 'n' && !filterKey;
	const byCoverage = inOrderOfN && !reversed;
	const rowsBeforeN = (n: number) =>
		targetCoverage.results.reduce(
			(sum, row) => (row.n < n ? sum + Number(row.solution_count) : sum),
			0
		);
	const coverageStart = (pageNumber: number) => {
		const offset = (pageNumber - 1) * pageSize;
		let before = 0;
		for (const row of targetCoverage.results) {
			const count = Number(row.solution_count);
			if (before + count > offset) return { n: row.n, skip: offset - before };
			before += count;
		}
		return null;
	};
	const pageStarts = () =>
		cached(`page-starts/${selectedCategory}/${sort}${filterKey}`, async () => {
			const keys = await db
				.prepare(
					`SELECT ${leadingKey ?? 'NULL'} AS k, max_term, discovered_at, id FROM submissions
					 WHERE category_id = ? ${filterCondition} ORDER BY ${submissionOrder('')}`
				)
				.bind(selectedCategory, ...filterBindings)
				.all<PageStart>();
			return keys.results.filter((_, index) => index % pageSize === 0);
		});
	// ?n=123 on an integer-target category (a click in the coverage table) leads
	// to the page on which the rows of N = 123 begin, and to the first of them.
	// The page comes from the cached list of page starts: it is the last page
	// that starts below N, or the next one when that page starts with the very
	// first row of N (one index lookup tells which).
	const jump = url.searchParams.get('n');
	if (jump !== null && selectedCategoryRow?.format === 'target' && requested) {
		const target = /^\d{1,4}$/.test(jump) ? Number(jump) : null;
		let jumpPage = 1;
		if (target !== null && inOrderOfN) {
			// The rows of N begin right after all rows of smaller N.
			jumpPage = Math.floor(rowsBeforeN(target) / pageSize) + 1;
		}
		redirect(
			302,
			`${categoryPath(selectedCategoryRow)}${jumpPage > 1 ? `?page=${jumpPage}` : ''}${target !== null ? `#n-${target}` : ''}`
		);
	}
	const loadPage = async () => {
		const seek = page > 1 && byCoverage ? coverageStart(page) : null;
		// In reverse order the pages near the start are the ones read (the far end
		// is the start of the usual order), so they step over the rows before
		// them and need no list of page starts of their own.
		const start = page > 1 && !seek && !reversed ? (await pageStarts())[page - 1] : undefined;
		const [selection, bindings] = seek
			? [
					`AND ${leadingKey} >= ? ORDER BY ${submissionOrder('')} LIMIT ? OFFSET ?`,
					[seek.n, pageSize, seek.skip]
				]
			: start
				? [
						`AND ${startCondition} ORDER BY ${submissionOrder('')} LIMIT ?`,
						[...startBindings(start), pageSize]
					]
				: [`ORDER BY ${submissionOrder('')} LIMIT ? OFFSET ?`, [pageSize, (page - 1) * pageSize]];
		const joined = await db
			.prepare(
				`SELECT s.id, s.category_id, s.contributor_id, s.left_terms, s.right_terms,
				 s.tool_text AS tool_name,
				 s.discovered_at AS created_at, s.date_note, s.family_k, s.also_exponents,
				 str.resource_id AS reference_id, str.role AS reference_role
				 FROM (SELECT * FROM submissions WHERE category_id = ? ${filterCondition} ${selection}) s
				 LEFT JOIN submission_resources str ON str.submission_id = s.id
				 ORDER BY ${submissionOrder('s.')}, ${REFERENCE_LINK_ORDER}`
			)
			.bind(selectedCategory, ...filterBindings, ...bindings)
			.all<Omit<JoinedRow<SubmissionRow>, 'username'> & { contributor_id: number }>();
		// One row per reference link of the page's rows (an index lookup per
		// row, no join to resources: titles come from the cached reference list).
		// The contributors' names are read once each, not once per row.
		const names = await contributorNames(
			db,
			joined.results.map((row) => row.contributor_id)
		);
		return {
			results: foldReferences(joined.results).map(({ contributor_id, ...row }) => ({
				...row,
				username: names.get(contributor_id) ?? ''
			}))
		};
	};
	// The recent-results view never renders the leaderboard table.
	const submissions = showRecent
		? { results: [] as SubmissionRow[] }
		: await cached(
				`table/${selectedCategory}/${sort}${reversed ? '/reverse' : ''}/${page}${filterKey}`,
				loadPage
			);
	const recentResults = showRecent
		? await cached('home/recent', async () => {
				const joined = await db
					.prepare(
						`SELECT s.id, s.category_id, contributor.name AS username,
					 s.left_terms, s.right_terms,
					 s.tool_text AS tool_name,
					 s.discovered_at AS created_at, s.date_note,
					 category.exponent, category.left_count, category.right_count,
					 category.format, category.notation,
					 str.resource_id AS reference_id, str.role AS reference_role
					 FROM (SELECT * FROM submissions
					       ORDER BY discovered_at DESC, id DESC LIMIT 30) s
					 JOIN contributors contributor ON contributor.id = s.contributor_id
					 JOIN categories category ON category.id = s.category_id
					 LEFT JOIN submission_resources str ON str.submission_id = s.id
					 ORDER BY s.discovered_at DESC, s.id DESC, ${REFERENCE_LINK_ORDER}`
					)
					.all<JoinedRow<RecentSubmissionRow>>();
				// The newest multigrades without a category, from their own table
				// (the index of migration 0002 keeps this at 30 rows).
				const loose = await db
					.prepare(
						`SELECT m.id, '' AS category_id, contributor.name AS username,
					 m.left_terms, m.right_terms,
					 m.tool_text AS tool_name,
					 m.discovered_at AS created_at, m.date_note,
					 m.exponent, m.left_count, m.right_count,
					 'equality' AS format, NULL AS notation, m.exponents,
					 mr.resource_id AS reference_id, mr.role AS reference_role
					 FROM (SELECT * FROM multigrades
					       ORDER BY discovered_at DESC, id DESC LIMIT 30) m
					 JOIN contributors contributor ON contributor.id = m.contributor_id
					 LEFT JOIN multigrade_resources mr ON mr.multigrade_id = m.id
					 ORDER BY m.discovered_at DESC, m.id DESC, ${REFERENCE_LINK_ORDER.replaceAll('str.', 'mr.')}`
					)
					.all<JoinedRow<RecentSubmissionRow> & { exponents: string }>();
				const multigrades = foldReferences(loose.results).map(({ exponents, ...row }) => {
					const powers = parsePowers(exponents);
					const signed = parseSigned(exponents);
					const shape = { powers, signed, left: row.left_count, right: row.right_count };
					const picked = powers.filter((power) => !signed.includes(power));
					return {
						...row,
						multigrade: {
							label: shapeLabel(shape),
							href: `/multigrade/?k=${picked.join(',')}&shape=${row.left_count},${row.right_count}`
						}
					};
				});
				const newest = [...foldReferences(joined.results), ...multigrades]
					.sort((left, right) =>
						left.created_at === right.created_at
							? right.id.localeCompare(left.id)
							: right.created_at.localeCompare(left.created_at)
					)
					.slice(0, 30);
				return { results: newest };
			})
		: { results: [] as RecentSubmissionRow[] };
	// What the search claims say about this category: how many there are, and
	// the furthest exhaustive search that starts at 0 (see /research/search-coverage/).
	const coverage = showRecent
		? null
		: await (async () => {
				// Only this category's claims; a claim raises its power's version.
				const own = (await claimsReading!).results;
				if (!own.length) return null;
				const best = own
					.filter(
						(claim) => claim.search_type === 'exhaustive' && BigInt(claim.lower_radius) === 0n
					)
					.sort((left, right) =>
						BigInt(left.upper_radius) < BigInt(right.upper_radius) ? 1 : -1
					)[0];
				return {
					count: own.length,
					best: best ? { upper: best.upper_radius, username: best.username } : null
				};
			})();
	const references = await referencesReading;
	const powers = await powersReading;
	const total = powers.reduce((sum, group) => sum + group.total, 0);
	const recentCategoryIds = new Set(recentResults.results.map((result) => result.category_id));
	const heading = selectedCategoryRow ? categoryHeading(selectedCategoryRow) : '';
	const canonicalPath =
		showRecent || !selectedCategoryRow ? '/' : categoryPath(selectedCategoryRow);
	// A family view is its own indexable list, so its canonical URL keeps ?k.
	const canonicalParameters = new URLSearchParams();
	if (familyFilter && requestedSort !== 'date') canonicalParameters.set('k', familyFilter);
	if (page > 1 && requestedSort !== 'date') canonicalParameters.set('page', String(page));
	const canonicalUrl = `https://powersums.jorisperrenet.com${canonicalPath}${canonicalParameters.size ? `?${canonicalParameters}` : ''}`;
	const pageSuffix = page > 1 ? ` — Page ${page}` : '';
	const familySuffix = familyFilter === null ? '' : ` — ${formatFamilies(familyFilter)}`;
	const metaTitle =
		!showRecent && selectedCategoryRow
			? `${categorySearchTitle(
					selectedCategoryRow,
					selectedCount,
					categoryCondition(selectedCategoryRow.id)?.phrase
				)}${familySuffix}${pageSuffix}`
			: 'Equal Sums of Powers — Verified Identities & Search Results';
	const metaDescription =
		!showRecent && selectedCategoryRow
			? selectedCategory !== ELLIPTIC_FAMILY_CATEGORY
				? categorySearchDescription(
						selectedCategoryRow,
						selectedCount,
						page,
						pageSize,
						categoryCondition(selectedCategoryRow.id)?.phrase
					)
				: `Browse ${filteredCount} machine-verified solutions of a⁴ + b⁴ + c⁴ + d⁴ = e⁴ ${
						familyFilter === null
							? 'with e = a + k³(b + c + d) for rational k or with two equal terms'
							: familyFilter === EQUAL_TERMS_FAMILY
								? 'with two equal terms, a = b'
								: `with e = a + k³(b + c + d) for k = ${familyFilter}`
					}, each on an elliptic curve with infinitely many solutions.`
			: `Explore ${total} machine-verified equal sums of like powers, near misses, and integer-target solutions with complete equations, methods, and documented search bounds.`;

	return {
		// Only the categories of the power being read travel to the page: the site
		// has close to two thousand, and the selector shows one power at a time.
		// The lists travel as rows of values under one line of field names
		// (src/lib/packed.ts).
		categories: pack(
			showRecent
				? []
				: categories.filter((category) => category.exponent === selectedCategoryRow?.exponent)
		),
		powers,
		submissions: pack(submissions.results),
		coverage,
		researchPosts: await researchPostsReading,
		parameterizations: await parameterizationsReading,
		gridGrades: await gridGradesReading,
		familyShapes: await familyShapesReading,
		multigradeCounts: await multigradeCountsReading,
		viewedShape: await viewedShapeReading,
		derivedFamily: await derivedFamilyReading,
		recentResults: recentResults.results,
		references: pack(references.results),
		targetCoverage: pack(targetCoverage.results),
		families,
		familyFilter,
		alsoOptions,
		alsoFilter,
		// The column appears once a filter or ?also=all asks for it.
		alsoShown: alsoParameter !== null,
		selectedCategory,
		// The typeset name and equation of this category, for the selector's readout.
		selectedTex:
			!showRecent && selectedCategoryRow
				? {
						label: katex.renderToString(categoryLabelTex(selectedCategoryRow)),
						equation: katex.renderToString(categoryEquationTex(selectedCategoryRow))
					}
				: null,
		sort,
		reversed,
		showRecent,
		// The welcome text of the home page is the only place they are shown.
		notationFormulas: showRecent ? notationFormulas : null,
		page,
		pageSize,
		// The number of rows listed, which a family filter narrows.
		selectedCount: filteredCount,
		total,
		heading,
		metaTitle,
		metaDescription,
		canonicalPath,
		canonicalUrl,
		// Paths of the categories this page links to: those of its power on a
		// category page; on the home page the ones it names and those of the
		// recent results. A category's id begins with its power, which is all a
		// path needs.
		// On a category page the browser works the paths out from the ids.
		categoryPaths: Object.fromEntries(
			(showRecent ? [...HOME_PAGE_CATEGORIES, ...recentCategoryIds] : []).flatMap((id) => {
				const exponent = powerOfCategory(id);
				return exponent ? [[id, categoryPath({ id, exponent })]] : [];
			})
		) as Record<string, string>,
		// Filtered lists of lower exponents are views of the category, not pages of their own.
		noindex: requestedSort === 'date' || alsoParameter !== null
	};
};

export const actions: Actions = {
	submitIdentity: async (event) => {
		const { request, platform } = event;
		const db = platform?.env.DB;
		if (!db)
			return fail(503, {
				kind: 'identity' as const,
				message: 'The database is not available in this environment.',
				categoryId: '',
				username: '',
				equationInput: ''
			});

		const data = await request.formData();
		const categoryId = String(data.get('category') ?? '');
		const username = String(data.get('username') ?? '').trim();
		const equationInput = String(data.get('equation') ?? '').trim();
		const resultToolName = String(data.get('resultToolName') ?? '').trim();
		const resultToolUrl = String(data.get('resultToolUrl') ?? '').trim();
		const website = String(data.get('website') ?? '');
		if (website)
			return fail(400, {
				kind: 'identity' as const,
				message: 'The submission could not be accepted.',
				categoryId,
				username,
				equationInput
			});
		const usernameError = validateUsername(username);
		if (usernameError) {
			return fail(400, {
				kind: 'identity' as const,
				message: usernameError,
				categoryId,
				username,
				equationInput
			});
		}
		if (resultToolName.length < 2 || resultToolName.length > 80) {
			return fail(400, {
				kind: 'identity' as const,
				message: 'Name the tool or program in 2–80 characters.',
				categoryId,
				username,
				equationInput
			});
		}
		// A link typed into the name field would be shown as plain text, not as the tool.
		if (/^(https?:\/\/|www\.)/i.test(resultToolName)) {
			return fail(400, {
				kind: 'identity' as const,
				message:
					'The tool name is a link. Give the tool a name there and put the link in “Tool link”.',
				categoryId,
				username,
				equationInput
			});
		}
		if (resultToolUrl.length > 300) {
			return fail(400, {
				kind: 'identity' as const,
				message: 'The tool or source-code link is too long.',
				categoryId,
				username,
				equationInput
			});
		}
		const resultUrlError = validateHttpUrl(resultToolUrl);
		if (resultUrlError) {
			return fail(400, {
				kind: 'identity' as const,
				message: resultUrlError,
				categoryId,
				username,
				equationInput
			});
		}
		if (resultToolUrl && !resultToolName) {
			return fail(400, {
				kind: 'identity' as const,
				message: 'Add a name for the linked tool or source code.',
				categoryId,
				username,
				equationInput
			});
		}
		const equationLines = equationInput
			.split(/\r?\n/)
			.map((line) => line.trim())
			.filter(Boolean);
		if (equationLines.length === 0) {
			return fail(400, {
				kind: 'identity' as const,
				message: 'Enter at least one equation.',
				categoryId,
				username,
				equationInput
			});
		}
		if (equationLines.length > 100) {
			return fail(400, {
				kind: 'identity' as const,
				message: 'Submit at most 100 equations at a time.',
				categoryId,
				username,
				equationInput
			});
		}

		// Without a chosen category every line goes to all the categories it
		// belongs to (src/lib/server/auto-category.ts).
		const automatic = categoryId === AUTO_CATEGORY;
		// Only the categories of the powers written in the lines are read (a line
		// whose power cannot be read off asks for all of them).
		const writtenPowers = new Set<number>();
		let anyPower = false;
		for (const line of equationLines) {
			const exponents = [...(shapeOf(line)?.exponents ?? [])].filter(
				(exponent) => Number.isInteger(exponent) && exponent >= 1 && exponent <= 99
			);
			if (!exponents.length) anyPower = true;
			for (const exponent of exponents) writtenPowers.add(exponent);
		}
		const chosenPower = categoryId === AUTO_CATEGORY ? null : powerOfCategory(categoryId);
		if (chosenPower) writtenPowers.add(chosenPower);
		const allCategories = (
			await db
				.prepare(
					`SELECT id, exponent, left_count, right_count, format, notation FROM categories
					 ${anyPower || !writtenPowers.size ? '' : `WHERE exponent IN (${[...writtenPowers].join(', ')})`}`
				)
				.all<CategoryShape>()
		).results;
		const chosenCategory = allCategories.find((category) => category.id === categoryId);
		if (!automatic && !chosenCategory)
			return fail(400, {
				kind: 'identity' as const,
				message: 'Choose a valid category.',
				categoryId,
				username,
				equationInput
			});

		type VerifiedResult = {
			category: CategoryShape;
			serializedLeft: string;
			serializedRight: string;
			key: string;
			familyK: string | null;
			alsoExponents: string | null;
			// The largest term in stored form, sent with the insert.
			maxTerm: number | string;
			line: number;
		};
		const verifiedResults: VerifiedResult[] = [];
		// Lines that fit no category but belong on the Multigrade page
		// (src/lib/server/multigrade-submission.ts).
		type MultigradeResult = {
			exponent: number;
			leftCount: number;
			rightCount: number;
			left: string;
			right: string;
			powers: number[];
			exponents: string;
			// The signed terms, when the line gave signs that a lower power needs.
			signedTerms: string | null;
			maxTerm: number | string;
			line: number;
		};
		const multigradeResults: MultigradeResult[] = [];
		const edges = categoryEdges(
			allCategories.filter(
				(category) =>
					category.format === 'equality' &&
					category.id === `${category.exponent}-${category.left_count}-${category.right_count}`
			)
		);
		const seenKeys = new Set<string>();
		// A line is skipped when it adds nothing to any category.
		const lineOutcome = equationLines.map(() => ({
			candidates: 0,
			reason: '',
			// Every reason a category did not take the line, for the table of results.
			notes: [] as string[],
			added: [] as CategoryShape[],
			// Where a line was added on the Multigrade page: its shape, as
			// ((k=2,4,6; ±1,3), 5, 5), and the powers that hold as written.
			multigrade: null as { label: string; plain: number[] } | null
		}));
		const categoryName = (category: CategoryShape) =>
			category.notation ??
			`(${category.exponent}, ${category.left_count}, ${category.right_count})`;
		const note = (index: number, text: string) => {
			lineOutcome[index].reason ||= text;
			if (!lineOutcome[index].notes.includes(text)) lineOutcome[index].notes.push(text);
		};
		// One row per pasted line: the categories it was added to and why not elsewhere.
		const lineResults = () =>
			equationLines.map((line, index) => ({
				text: line.length > 400 ? `${line.slice(0, 400)}…` : line,
				added: [
					...lineOutcome[index].added.map((category) => ({
						name: categoryName(category),
						path: categoryPath(category)
					})),
					...(lineOutcome[index].multigrade
						? [
								{
									name: `Multigrade ${lineOutcome[index].multigrade!.label}`,
									path: `/multigrade/?k=${lineOutcome[index].multigrade!.plain.join(',')}`
								}
							]
						: [])
				],
				notes: lineOutcome[index].notes
			}));
		for (const [index, written] of equationLines.entries()) {
			let matches: CategoryMatch[];
			// A line may give signs, (-16)^6 for a negative term: the terms are
			// read as positive and the signs serve the odd lower powers only.
			const given = splitSignedLine(written);
			let line = given?.line ?? written;
			let signs: GivenSigns | null = null;
			try {
				if (given) {
					const power = shapeOf(given.line)?.exponents;
					if (!power || power.size !== 1) {
						throw new Error('Write one power when you give signs, as in 21^6 + (-16)^6 = …');
					}
					const resolved = resolveSignedLine(given.signs, [...power][0]);
					if (typeof resolved === 'string') throw new Error(resolved);
					line = resolved.line;
					signs = resolved.signs;
				} else {
					const lifted = liftLine(line);
					if (lifted) {
						line = lifted.line;
						// A note only: a later reason for not adding the line stays the reason.
						lineOutcome[index].notes.push(
							`holds for k = ${lifted.to} as well, so it is read as a solution in ${lifted.to}th powers.`
						);
					}
				}
				if (automatic) {
					const found = matchCategories(line, allCategories);
					if (!found.matches.length) {
						// No category takes it: it may still be a multigrade.
						const multigrade = matchMultigrade(line, edges, signs);
						if (!('match' in multigrade)) throw new Error(multigrade.reason ?? found.reason);
						const { exponent, verified, powers, exponents } = multigrade.match;
						const left = serializeTerms(verified.left);
						const right = serializeTerms(verified.right);
						const key = `multigrade\u0000${left}=${right}`;
						if (seenKeys.has(key)) {
							note(index, 'the identity occurs more than once in this paste.');
							continue;
						}
						seenKeys.add(key);
						lineOutcome[index].candidates += 1;
						multigradeResults.push({
							exponent,
							leftCount: verified.left.length,
							rightCount: verified.right.length,
							left,
							right,
							powers,
							exponents,
							signedTerms:
								signs && exponents.includes('s')
									? JSON.stringify([signs.left, signs.right].map((side) => side.map(String)))
									: null,
							maxTerm: maxTermKey([...verified.left, ...verified.right]),
							line: index
						});
						continue;
					}
					matches = found.matches;
				} else {
					matches = [
						{ category: chosenCategory!, verified: parseAndVerify(line, chosenCategory!) }
					];
				}
			} catch (error) {
				note(
					index,
					error instanceof Error ? error.message : 'That equation could not be verified.'
				);
				continue;
			}
			for (const { category, verified } of matches) {
				// (4, 1, 4) records only the solutions in an elliptic-curve family.
				const familyK =
					category.id === ELLIPTIC_FAMILY_CATEGORY
						? ellipticFamilies(verified.left[0], verified.right)
						: null;
				if (category.id === ELLIPTIC_FAMILY_CATEGORY && familyK === null) {
					note(
						index,
						'(4, 1, 4) records only solutions in an elliptic-curve family, with e = a + k³(b + c + d) for a rational k or with two equal terms, and this one is in neither.'
					);
					continue;
				}
				const serializedLeft = serializeTerms(verified.left);
				const serializedRight = serializeTerms(verified.right);
				const key = `${category.id}\u0000${identityKey(serializedLeft, serializedRight, category)}`;
				if (seenKeys.has(key)) {
					note(index, 'the identity occurs more than once in this paste.');
					continue;
				}
				seenKeys.add(key);
				lineOutcome[index].candidates += 1;
				verifiedResults.push({
					category,
					serializedLeft,
					serializedRight,
					key,
					familyK,
					maxTerm: maxTermKey([...verified.left, ...verified.right]),
					alsoExponents:
						category.format === 'equality' || category.format === undefined
							? serializeAlso(
									alsoExponents(verified.left, verified.right, category.exponent, signs)
								)
							: null,
					line: index
				});
			}
		}
		// One index lookup per identity on submissions_by_category_identity
		// (migration 0025), per category and in chunks that stay under D1's limit
		// of 100 bound parameters.
		const existingKeys = new Set<string>();
		const byCategory = new Map<string, VerifiedResult[]>();
		for (const result of verifiedResults) {
			byCategory.set(result.category.id, [...(byCategory.get(result.category.id) ?? []), result]);
		}
		for (const [id, results] of byCategory) {
			const keys = results.map((result) => result.key.slice(id.length + 1));
			for (let start = 0; start < keys.length; start += 90) {
				const chunk = keys.slice(start, start + 90);
				const existing = await db
					.prepare(
						`SELECT identity_key FROM submissions
						 WHERE category_id = ? AND identity_key IN (${chunk.map(() => '?').join(', ')})`
					)
					.bind(id, ...chunk)
					.all<{ identity_key: string }>();
				for (const result of existing.results)
					existingKeys.add(`${id}\u0000${result.identity_key}`);
			}
		}
		const newResults = verifiedResults.filter((result) => {
			if (!existingKeys.has(result.key)) return true;
			lineOutcome[result.line].candidates -= 1;
			lineOutcome[result.line].reason ||= 'the result is already on the leaderboard.';
			const already = `already in ${categoryName(result.category)}.`;
			if (!lineOutcome[result.line].notes.includes(already))
				lineOutcome[result.line].notes.push(already);
			return false;
		});
		for (const result of newResults) lineOutcome[result.line].added.push(result.category);
		// The multigrades table holds each identity once.
		const existingMultigrades = new Set<string>();
		for (let start = 0; start < multigradeResults.length; start += 90) {
			const chunk = multigradeResults.slice(start, start + 90);
			const existing = await db
				.prepare(
					`SELECT left_terms, right_terms FROM multigrades
					 WHERE left_terms IN (${chunk.map(() => '?').join(', ')})`
				)
				.bind(...chunk.map((result) => result.left))
				.all<{ left_terms: string; right_terms: string }>();
			for (const row of existing.results) {
				existingMultigrades.add(`${row.left_terms}=${row.right_terms}`);
			}
		}
		const newMultigrades = multigradeResults.filter((result) => {
			if (!existingMultigrades.has(`${result.left}=${result.right}`)) return true;
			lineOutcome[result.line].candidates -= 1;
			note(result.line, 'already on the Multigrade page.');
			return false;
		});
		const multigradeShape = (result: MultigradeResult) => {
			const { plain, signed } = splitPowers(storedEntries(result.exponents));
			return {
				label: `((k=${writePowers(plain, signed, 'compact')}), ${result.leftCount}, ${result.rightCount})`,
				plain
			};
		};
		for (const result of newMultigrades)
			lineOutcome[result.line].multigrade = multigradeShape(result);
		const skipped = lineOutcome
			.map((outcome, index) => ({ ...outcome, index }))
			.filter((outcome) => outcome.candidates === 0);
		const skippedCount = skipped.length;
		if (newResults.length === 0 && newMultigrades.length === 0) {
			return fail(409, {
				kind: 'identity' as const,
				message: 'No results were added.',
				lines: lineResults(),
				categoryId,
				username,
				equationInput
			});
		}

		try {
			const submissionIds = newResults.map(() => crypto.randomUUID());
			// The largest term, the date and the identity key go in with the row, so
			// that no trigger has to write the row a second time (migration 0086).
			const now = storedTimestamp();
			const statement = db.prepare(
				`INSERT INTO submissions
					 (id, category_id, contributor_id, left_terms, right_terms, tool_text, family_k,
					  also_exponents, max_term, discovered_at, identity_key)
					 SELECT ?, ?, id, ?, ?, ?, ?, ?, ?, ?, ? FROM contributors WHERE name = ?`
			);
			const statements = [
				db.prepare('INSERT OR IGNORE INTO contributors (name) VALUES (?)').bind(username),
				...newResults.map((verified, index) =>
					statement.bind(
						submissionIds[index],
						verified.category.id,
						verified.serializedLeft,
						verified.serializedRight,
						resultToolUrl ? null : resultToolName || null,
						verified.familyK,
						verified.alsoExponents,
						verified.maxTerm,
						now,
						verified.key.slice(verified.category.id.length + 1),
						username
					)
				)
			];
			const multigradeIds = newMultigrades.map(() => crypto.randomUUID());
			const multigradeStatement = db.prepare(
				`INSERT INTO multigrades
					 (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms,
					  exponents, tool_text, max_term, discovered_at, signed_terms)
					 SELECT ?, ?, ?, ?, id, ?, ?, ?, ?, ?, ?, ? FROM contributors WHERE name = ?`
			);
			newMultigrades.forEach((result, index) =>
				statements.push(
					multigradeStatement.bind(
						multigradeIds[index],
						result.exponent,
						result.leftCount,
						result.rightCount,
						result.left,
						result.right,
						result.exponents,
						resultToolUrl ? null : resultToolName || null,
						result.maxTerm,
						now,
						result.signedTerms,
						username
					)
				)
			);
			if (resultToolUrl) {
				statements.push(
					db
						.prepare(`INSERT OR IGNORE INTO resources (title, url) VALUES (?, ?)`)
						.bind(resultToolName, resultToolUrl)
				);
				for (const submissionId of submissionIds) {
					statements.push(
						db
							.prepare(
								`INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
								 SELECT submissions.id, resources.id, 'tool'
								 FROM submissions, resources
								 WHERE submissions.id = ? AND resources.url = ?`
							)
							.bind(submissionId, resultToolUrl)
					);
				}
				for (const multigradeId of multigradeIds) {
					statements.push(
						db
							.prepare(
								`INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
								 SELECT multigrades.id, resources.id, 'tool'
								 FROM multigrades, resources
								 WHERE multigrades.id = ? AND resources.url = ?`
							)
							.bind(multigradeId, resultToolUrl)
					);
				}
			}
			// The counters and versions the new rows move are written once for the
			// whole batch, between a statement that makes the per-row triggers skip
			// and one that lets them count again (migration 0088).
			if (await bookkeepingIsDeferrable(db)) {
				const { before, after } = deferredBookkeeping(
					db,
					newResults.map((verified) => ({
						categoryId: verified.category.id,
						exponent: verified.category.exponent,
						leftCount: verified.category.left_count,
						rightCount: verified.category.right_count,
						format: verified.category.format,
						rightTerms: verified.serializedRight,
						alsoExponents: verified.alsoExponents
					})),
					newMultigrades.map((result) => ({
						exponent: result.exponent,
						leftCount: result.leftCount,
						rightCount: result.rightCount,
						exponents: result.exponents
					}))
				);
				statements.unshift(...before);
				statements.push(...after);
			}
			await db.batch(statements);
		} catch (error) {
			if (error instanceof Error && /unique/i.test(error.message)) {
				return fail(409, {
					kind: 'identity' as const,
					message: 'At least one result in that list is already on the leaderboard.',
					categoryId,
					username,
					equationInput
				});
			}
			throw error;
		}

		// "2 to (5, 1, 4) and 2 to (5, 5; N)", in the order the categories first occur.
		const addedPerCategory = new Map<string, { category: CategoryShape; count: number }>();
		for (const { category } of newResults) {
			const entry = addedPerCategory.get(category.id) ?? { category, count: 0 };
			entry.count += 1;
			addedPerCategory.set(category.id, entry);
		}
		const destinations = [
			...[...addedPerCategory.values()].map(
				({ category, count }) => `${count} to ${categoryName(category)}`
			),
			// "3 to Multigrade ((k=2,4,6; ±1,3), 5, 5)", one entry per shape.
			...[
				...newMultigrades
					.map((result) => multigradeShape(result).label)
					.reduce(
						(counts, label) => counts.set(label, (counts.get(label) ?? 0) + 1),
						new Map<string, number>()
					)
			].map(([label, count]) => `${count} to Multigrade ${label}`)
		].join(', ');
		const addedCount = newResults.length + newMultigrades.length;

		notify(event, {
			subject: `${addedCount} ${addedCount === 1 ? 'result' : 'results'} added: ${destinations}`,
			by: `${username} (visitor)`,
			path: '/',
			details: [
				resultToolName && `Tool: ${resultToolName} ${resultToolUrl}`,
				// Every line that added something, with where it went: at most 100
				// lines can be sent at a time.
				...lineResults()
					.filter((line) => line.added.length)
					.slice(0, 100)
					.map((line) => `${line.text}\n  → ${line.added.map((added) => added.name).join(', ')}`)
			]
		});
		indexNow(event, [
			'/',
			...[...addedPerCategory.values()].map(({ category }) => categoryPath(category)),
			...(newMultigrades.length ? ['/multigrade/'] : [])
		]);

		return {
			kind: 'identity' as const,
			success: true,
			message: `${equationLines.length - skippedCount} of ${equationLines.length} ${equationLines.length === 1 ? 'line' : 'lines'} added (${destinations}).`,
			lines: lineResults(),
			categoryId,
			username: '',
			equationInput: ''
		};
	}
};
