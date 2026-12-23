import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { notify } from '$lib/server/notify';
import { currentEditor, loadPost, loadRevision, requireEditorAndPost } from '$lib/server/research';
import {
	parameterizationOf,
	removeParameterization,
	saveParameterization
} from '$lib/server/parameterizations';
import { readShapes, shapesAsText } from '$lib/parameterization';

// For editors: what makes a research page a parameterization. Its text is
// edited like that of any page; here are its grade and the shapes it lands in.
export const load: PageServerLoad = async ({ platform, cookies, params }) => {
	const db = platform?.env.DB;
	if (!db) error(503, 'The database is not available.');
	const editor = await currentEditor(db, cookies);
	if (!editor) redirect(303, '/research/login/');
	const post = await loadPost(db, params.slug);
	if (!post || !post.current_revision_id) error(404, 'Page not found');
	if (post.kind !== 'note') error(404, 'Only a research note can be a parameterization.');
	const revision = await loadRevision(db, post.current_revision_id);
	const current = await parameterizationOf(db, post.id);
	return {
		slug: post.slug,
		title: revision?.title ?? post.slug,
		isParameterization: current !== null,
		values: { grade: current?.grade ?? '', shapes: current ? shapesAsText(current.shapes) : '' }
	};
};

export const actions: Actions = {
	save: async (event) => {
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const data = await event.request.formData();
		const grade = String(data.get('grade') ?? '');
		const text = String(data.get('shapes') ?? '').replace(/\r\n/g, '\n');
		const values = { grade, shapes: text };
		if (post.kind !== 'note')
			return fail(400, { message: 'Only a research note can be a parameterization.', values });
		if (grade !== 'family' && grade !== 'elliptic')
			return fail(400, { message: 'Choose the kind of family.', values });
		const shapes = readShapes(text);
		if (typeof shapes === 'string') return fail(400, { message: shapes, values });
		await saveParameterization(db, post.id, grade, shapes);
		notify(event, {
			subject: `Parameterization: grade and shapes changed, ${post.slug}`,
			by: editor.name,
			path: `/research/${post.slug}/`,
			details: [`${grade}, ${shapes.length} shape${shapes.length === 1 ? '' : 's'}`]
		});
		redirect(303, `/research/${post.slug}/`);
	},
	// The page stays; it is an ordinary research note again.
	remove: async (event) => {
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		await removeParameterization(db, post.id);
		notify(event, {
			subject: `No longer a parameterization: ${post.slug}`,
			by: editor.name,
			path: `/research/${post.slug}/`
		});
		redirect(303, `/research/${post.slug}/`);
	}
};
