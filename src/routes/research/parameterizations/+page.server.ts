import type { PageServerLoad } from './$types';
import { allFamilies, bucketGrid } from '$lib/server/parameterizations';
import { currentEditor } from '$lib/server/research';
import { createQueryCache } from '$lib/server/cache';

// Every parameterization by name, grouped by largest power: the one place
// from which they are all reached and edited, under an overview of what is
// known per power and number of terms. An editor also sees the families that
// are not published, read live. With ?k=6&terms=8 only the families for that
// power and that total number of terms are listed, and with ?k=5&shape=4,6
// only those with 4 against 6 terms: the grid of a power links here for the
// numbers of terms that have a family and no category.
export const load: PageServerLoad = async ({ platform, cookies, url }) => {
	const db = platform?.env.DB;
	if (!db) return { families: [], grid: [], picked: null };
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
	return {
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
