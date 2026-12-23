import { error, json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { familyText } from '$lib/server/parameterizations';

// The typeset text of one published family, for the boxes on category pages
// and the Multigrade page, which fetch it when a family is opened: sent with
// the page, the texts of twenty families weigh megabytes.
export const GET: RequestHandler = async ({ platform, params }) => {
	const db = platform?.env.DB;
	if (!db) error(503, 'The database is not available.');
	const html = await familyText(db, platform?.ctx, params.slug);
	if (html === null) error(404, 'No such parameterization');
	return json({ html }, { headers: { 'cache-control': 'public, max-age=300' } });
};
