// Pages of one power are cached under that power's version (migration 0082),
// so that a change to one power leaves the pages of the others in the cache.
// These helpers say which power a page belongs to.

import type { D1Database } from '@cloudflare/workers-types';

const MAX_POWER = 20;

function valid(power: number) {
	return Number.isInteger(power) && power >= 2 && power <= MAX_POWER ? power : null;
}

// The power of a category id such as "6-3-3", "5-5-n" or "6-1-7-coprime-7".
export function powerOfCategory(id: string | null | undefined) {
	const match = id?.match(/^(\d{1,2})-/);
	return match ? valid(Number(match[1])) : null;
}

// The power a request is about: a category page (/6th-powers/6-3-3/) or the
// export of a category (/export.csv?category=6-3-3). Null for every other page.
export function powerOfRequest(url: URL) {
	const page = url.pathname.match(/^\/(\d{1,2})(?:st|nd|rd|th)-powers\//);
	if (page) return valid(Number(page[1]));
	if (url.pathname === '/export.csv') return powerOfCategory(url.searchParams.get('category'));
	return null;
}

export function powerPath(exponent: number) {
	return `/${exponent}${exponent === 1 ? 'st' : exponent === 2 ? 'nd' : exponent === 3 ? 'rd' : 'th'}-powers/`;
}

// The powers of the site with their numbers of solutions, for the bar of
// powers: 18 rows, where the categories table has two thousand. Each tab leads
// straight to the power's category with the most results, the one /4th-powers/
// redirects to ([power]/+page.server.ts, the same order): a click on a tab is
// then one request, where the redirect made it two in a row.
export async function loadPowers(db: D1Database) {
	const order = 'submission_count DESC, left_count + right_count, left_count, id';
	const result = await db
		.prepare(
			`SELECT exponent, solution_count,
			        COALESCE(
			          (SELECT id FROM categories c WHERE c.exponent = p.exponent
			             AND c.submission_count > 0 ORDER BY ${order} LIMIT 1),
			          (SELECT id FROM categories c WHERE c.exponent = p.exponent
			           ORDER BY ${order} LIMIT 1)
			        ) AS landing
			 FROM power_versions p ORDER BY exponent`
		)
		.all<{ exponent: number; solution_count: number; landing: string | null }>();
	return result.results.map(({ exponent, solution_count, landing }) => ({
		exponent,
		path: `${powerPath(exponent)}${landing ? `${landing}/` : ''}`,
		total: Number(solution_count)
	}));
}
