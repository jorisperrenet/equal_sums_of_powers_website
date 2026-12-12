import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { TOKEN_COOKIE, findEditorByToken } from '$lib/server/research';

export const load: PageServerLoad = async ({ parent }) => {
	const { editor } = await parent();
	return { editor };
};

export const actions: Actions = {
	login: async ({ request, platform, cookies, url }) => {
		const db = platform?.env.DB;
		if (!db) return fail(503, { message: 'The database is not available.' });
		const token = String((await request.formData()).get('token') ?? '').trim();
		const editor = await findEditorByToken(db, token);
		if (!editor) return fail(400, { message: 'That token is not valid or has been revoked.' });
		cookies.set(TOKEN_COOKIE, token, {
			path: '/research',
			httpOnly: true,
			sameSite: 'lax',
			secure: url.protocol === 'https:',
			maxAge: 60 * 60 * 24 * 90
		});
		redirect(303, '/research/');
	},
	logout: async ({ cookies }) => {
		cookies.delete(TOKEN_COOKIE, { path: '/research' });
		redirect(303, '/research/');
	}
};
