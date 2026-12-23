import type { Actions, PageServerLoad } from './$types';
import { createQueryCache } from '$lib/server/cache';
import { claimSearch, loadSearchClaims } from '$lib/server/search-claims';

type CategoryRow = {
	id: string;
	exponent: number;
	left_count: number;
	right_count: number;
	format: 'equality' | 'near_miss' | 'target';
	notation: string | null;
};

const suffix = (exponent: number) =>
	exponent === 1 ? 'st' : exponent === 2 ? 'nd' : exponent === 3 ? 'rd' : 'th';

// The list of reported search ranges and the form that adds one. A category
// page links here with ?category=<id>, which preselects it in the form.
export const load: PageServerLoad = async ({ platform, url }) => {
	const db = platform?.env.DB;
	if (!db) {
		return {
			categories: [],
			categoryPaths: {},
			searchClaims: [],
			referenceIds: [],
			referenceLinks: [],
			preselect: null
		};
	}
	// The list of categories changes only when a category is added or renamed.
	const categories = await createQueryCache(
		platform,
		url.origin,
		'categories'
	)('coverage/categories', async () => {
		const result = await db
			.prepare(`SELECT id, exponent, left_count, right_count, format, notation FROM categories`)
			.all<CategoryRow>();
		// Sorted here: the database has no index in this order and would count
		// every row a second time for sorting it.
		return result.results.sort(
			(one, other) =>
				one.exponent - other.exponent ||
				one.left_count - other.left_count ||
				one.right_count - other.right_count
		);
	});
	// The claims and the references have versions of their own (migration 0092):
	// a new solution changes neither.
	const searchClaims = await createQueryCache(
		platform,
		url.origin,
		'search-claims'
	)('home/search-claims', () => loadSearchClaims(db));
	// The numbering of the references page: by id.
	const references = await createQueryCache(
		platform,
		url.origin,
		'references'
	)('coverage/references', async () => {
		const result = await db
			.prepare('SELECT id, title, url FROM resources ORDER BY id ASC')
			.all<{ id: number; title: string; url: string }>();
		return result.results;
	});
	const requested = url.searchParams.get('category');
	return {
		categories,
		categoryPaths: Object.fromEntries(
			categories.map((category) => [
				category.id,
				`/${category.exponent}${suffix(category.exponent)}-powers/${category.id}/`
			])
		),
		searchClaims: searchClaims.results,
		referenceIds: references.map((reference) => reference.id),
		referenceLinks: references.map(({ title, url: link }) => ({ title, url: link })),
		preselect: categories.some((category) => category.id === requested) ? requested : null
	};
};

export const actions: Actions = { claimSearch };
