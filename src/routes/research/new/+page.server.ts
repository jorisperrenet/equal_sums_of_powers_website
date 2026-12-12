import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { notify } from '$lib/server/notify';
import {
	BODY_LIMIT,
	KINDS,
	KIND_LABEL,
	requireEditor,
	readPostInput,
	saveRevision,
	setCategories,
	slugify,
	validatePostInput,
	validateSlug,
	type Kind
} from '$lib/server/research';

function kindFrom(value: string | null): Kind {
	return KINDS.includes(value as Kind) ? (value as Kind) : 'note';
}

export const load: PageServerLoad = async ({ parent, url }) => {
	const { editor } = await parent();
	if (!editor) redirect(303, '/research/login/');
	const kind = kindFrom(url.searchParams.get('kind'));
	return { kind, kindLabel: KIND_LABEL[kind], bodyLimit: BODY_LIMIT[kind] };
};

export const actions: Actions = {
	default: async (event) => {
		const { request, url } = event;
		const { db, editor } = await requireEditor(event);
		const kind = kindFrom(url.searchParams.get('kind'));
		const data = await request.formData();
		const input = readPostInput(data);
		const categories = String(data.get('categories') ?? '');
		const slug = String(data.get('slug') ?? '').trim() || slugify(input.title);
		const values = { ...input, categories, slug };
		const problem = validateSlug(slug) ?? validatePostInput(kind, input);
		if (problem) return fail(400, { message: problem, values });
		if (await db.prepare('SELECT 1 FROM posts WHERE slug = ?').bind(slug).first()) {
			return fail(400, { message: 'A page with that address already exists.', values });
		}
		const post = await db
			.prepare(
				`INSERT INTO posts (slug, kind, state, problem_status) VALUES (?, ?, 'draft', ?) RETURNING id`
			)
			.bind(slug, kind, kind === 'problem' ? 'open' : null)
			.first<{ id: number }>();
		await saveRevision(
			db,
			post!.id,
			{ editorId: editor.id, name: editor.name },
			{
				...input,
				comment: input.comment || 'Created'
			}
		);
		await setCategories(db, post!.id, categories);
		notify(event, {
			subject: `New ${kind} (draft): ${input.title}`,
			by: editor.name,
			path: `/research/${slug}/`
		});
		redirect(303, `/research/${slug}/`);
	}
};
