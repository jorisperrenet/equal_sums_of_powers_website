import { error, redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';
import { createQueryCache } from '$lib/server/cache';

// An address such as /4th-powers/ has no page of its own: it leads to that
// power's category with the most results (the one its tab opens), so that a
// shortened link works and search engines do not find a dead end.
export const load: PageServerLoad = async ({ params, platform, url }) => {
	const match = params.power.match(/^(\d{1,2})(?:st|nd|rd|th)-powers$/);
	const db = platform?.env.DB;
	if (!match || !db) error(404, 'Not found');
	const power = Number(match[1]);
	// The answer changes only with the power's own data, so it is kept under
	// that power's version: the bar of powers on every page links here.
	const cached = createQueryCache(platform, url.origin, power);
	// The category with the most solutions comes first in the index of the
	// categories that have any (migration 0092), so one row is read. A power
	// without solutions has no entry there and is looked up among all its
	// categories, as every power was before.
	const order = 'submission_count DESC, left_count + right_count, left_count, id';
	const category = await cached('landing', async () => ({
		id:
			(await db
				.prepare(
					`SELECT id FROM categories WHERE exponent = ? AND submission_count > 0
					 ORDER BY ${order} LIMIT 1`
				)
				.bind(power)
				.first<string>('id')) ??
			(await db
				.prepare(`SELECT id FROM categories WHERE exponent = ? ORDER BY ${order} LIMIT 1`)
				.bind(power)
				.first<string>('id'))
	}));
	if (!category.id) error(404, 'Not found');
	redirect(308, `/${params.power}/${category.id}/`);
};
