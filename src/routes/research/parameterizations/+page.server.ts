import type { PageServerLoad } from './$types';
import {
	allFamilies,
	bucketGrid,
	cellDivisions,
	loadMultigradeShapes,
	loadStepRows,
	BUCKET_POWERS,
	BUCKET_TERMS
} from '$lib/server/parameterizations';
import { cachedCategoryPaths } from '$lib/server/rendering';
import { currentEditor } from '$lib/server/research';
import { createQueryCache } from '$lib/server/cache';

// Every parameterization by name, grouped by largest power: the one place
// from which they are all reached and edited, under an overview of what is
// known per power and number of terms. An editor also sees the families that
// are not published, read live. With ?k=6&terms=8 only the families for that
// power and that total number of terms are listed, and with ?k=5&shape=4,6
// only those with 4 against 6 terms: the grid of a power links here for the
// numbers of terms that have a family and no category. Every cell of the
// overview links here too, so for a cell the page also says what is known for
// each way of dividing its terms over the two sides, with the categories.
export const load: PageServerLoad = async ({ platform, cookies, url }) => {
	const db = platform?.env.DB;
	if (!db) return { families: [], grid: [], picked: null, cell: null };
	const editor = await currentEditor(db, cookies);
	const cached = createQueryCache(platform, url.origin, 'research');
	const [families, grid] = await Promise.all([
		editor ? allFamilies(db, true) : cached('parameterizations/all', () => allFamilies(db, false)),
		cached('parameterizations/grid', () => bucketGrid(db))
	]);
	const k = Number(url.searchParams.get('k'));
	const sides = /^(\d{1,2}),(\d{1,2})$/.exec(url.searchParams.get('shape') ?? '');
	const [left, right] = sides ? [Number(sides[1]), Number(sides[2])].sort((a, b) => a - b) : [0, 0];
	const terms = sides ? left + right : Number(url.searchParams.get('terms'));
	const picked =
		Number.isInteger(k) &&
		Number.isInteger(terms) &&
		k >= 2 &&
		k <= 20 &&
		terms >= 2 &&
		terms <= 120 &&
		(!sides || left >= 1)
			? { k, terms, sides: sides ? ([left, right] as [number, number]) : null }
			: null;
	const inGrid =
		picked &&
		!picked.sides &&
		picked.k >= BUCKET_POWERS.from &&
		picked.k <= BUCKET_POWERS.to &&
		picked.terms >= BUCKET_TERMS.from &&
		picked.terms <= BUCKET_TERMS.to;
	let cell = null;
	if (picked && inGrid) {
		const [divisions, paths] = await Promise.all([
			// Both pieces are shared by all cells: a crawler walking the overview
			// then reads no rows of its own per cell.
			cached(`parameterizations/cell/${picked.k}/${picked.terms}`, async () => {
				const [rows, shapes] = await Promise.all([
					cached('parameterization-steps', () => loadStepRows(db)),
					createQueryCache(
						platform,
						url.origin,
						'multigrade'
					)('multigrade-shapes', () => loadMultigradeShapes(db))
				]);
				return cellDivisions(db, picked.k, picked.terms, rows, shapes);
			}),
			cachedCategoryPaths(db, platform, url.origin)()
		]);
		cell = {
			state:
				grid.find((row) => row.k === picked.k)?.cells.find((c) => c.r === picked.terms)?.state ??
				'none',
			divisions: divisions.map((division) => ({
				...division,
				path: paths[`${picked.k},${division.left},${division.right}`] ?? null
			}))
		};
	}
	return {
		cell,
		families: picked
			? families.filter((family) =>
					family.shapes.some(
						(shape) =>
							shape.powers.includes(picked.k) &&
							!shape.signed?.includes(picked.k) &&
							shape.left + shape.right === picked.terms &&
							(!picked.sides || shape.left === picked.sides[0])
					)
				)
			: families,
		total: families.filter((family) => family.state === 'published').length,
		grid,
		picked
	};
};
