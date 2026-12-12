import { error, redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

// An address such as /4th-powers/ has no page of its own: it leads to that
// power's category with the most results (the one its tab opens), so that a
// shortened link works and search engines do not find a dead end.
export const load: PageServerLoad = async ({ params, platform }) => {
	const match = params.power.match(/^(\d{1,2})(?:st|nd|rd|th)-powers$/);
	const db = platform?.env.DB;
	if (!match || !db) error(404, 'Not found');
	const category = await db
		.prepare(
			`SELECT id FROM categories WHERE exponent = ?
			 ORDER BY submission_count DESC, left_count + right_count, left_count, id LIMIT 1`
		)
		.bind(Number(match[1]))
		.first<{ id: string }>();
	if (!category) error(404, 'Not found');
	redirect(308, `/${params.power}/${category.id}/`);
};
