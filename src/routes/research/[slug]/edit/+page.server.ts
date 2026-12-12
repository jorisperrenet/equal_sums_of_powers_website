import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { indexNow } from '$lib/server/indexnow';
import { notify } from '$lib/server/notify';
import {
	BODY_LIMIT,
	currentEditor,
	loadPost,
	loadRevision,
	readPostInput,
	requireEditorAndPost,
	saveRevision,
	setCategories,
	validatePostInput
} from '$lib/server/research';

export const load: PageServerLoad = async ({ platform, cookies, params }) => {
	const db = platform?.env.DB;
	if (!db) error(503, 'The database is not available.');
	const editor = await currentEditor(db, cookies);
	if (!editor) redirect(303, '/research/login/');
	const post = await loadPost(db, params.slug);
	if (!post || !post.current_revision_id) error(404, 'Page not found');
	const revision = await loadRevision(db, post.current_revision_id);
	if (!revision) error(404, 'Page not found');
	const categories = await db
		.prepare('SELECT category_id FROM post_categories WHERE post_id = ? ORDER BY category_id')
		.bind(post.id)
		.all<{ category_id: string }>();
	return {
		post,
		baseRevision: revision.id,
		bodyLimit: BODY_LIMIT[post.kind],
		values: {
			title: revision.title,
			body: revision.body,
			sources: revision.sources,
			further: revision.further,
			comment: '',
			categories: categories.results.map((row) => row.category_id).join(' ')
		}
	};
};

export const actions: Actions = {
	default: async (event) => {
		const { request } = event;
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const data = await request.formData();
		const input = readPostInput(data);
		const categories = String(data.get('categories') ?? '');
		const values = { ...input, categories };
		const problem = validatePostInput(post.kind, input);
		if (problem) return fail(400, { message: problem, values });
		if (post.kind === 'note' && post.state === 'published' && !input.sources) {
			return fail(400, {
				message: 'A published note must keep its “Sources and credits”.',
				values
			});
		}
		// Someone else saved while this form was open: do not overwrite silently.
		const base = Number(data.get('baseRevision'));
		if (base !== post.current_revision_id) {
			return fail(409, {
				message:
					'This page was changed by someone else while you were editing. Your text is kept below; open the history in another tab, merge the changes, then save again.',
				values,
				baseRevision: post.current_revision_id
			});
		}
		await saveRevision(db, post.id, { editorId: editor.id, name: editor.name }, input);
		await setCategories(db, post.id, categories);
		notify(event, {
			subject: `Edited: ${input.title}`,
			by: editor.name,
			path: `/research/${post.slug}/history/`,
			details: [input.comment && `Comment: ${input.comment}`, `State: ${post.state}`]
		});
		if (post.state === 'published') indexNow(event, [`/research/${post.slug}/`]);
		redirect(303, `/research/${post.slug}/`);
	}
};
