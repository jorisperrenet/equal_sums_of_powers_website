import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions } from './$types';
import { notify } from '$lib/server/notify';
import { currentEditor, saveRevision, slugify, validatePostInput } from '$lib/server/research';
import { PENDING_FAMILIES_LIMIT, saveParameterization } from '$lib/server/parameterizations';
import { familyMarkdown, readShape } from '$lib/parameterization';

const text = (data: FormData, name: string) =>
	String(data.get(name) ?? '')
		.replace(/\r\n/g, '\n')
		.trim();

// A visitor sends in a family. It becomes a research page that waits for
// review, with the grade and one shape, whose example is checked here; an
// editor checks the identity, edits the page if needed and publishes it.
// An editor who sends one in gets a draft under their own name and lands on
// it, to add further shapes and publish.
export const actions: Actions = {
	default: async (event) => {
		const { request, platform, cookies } = event;
		const db = platform?.env.DB;
		if (!db) error(503, 'The database is not available.');
		const editor = await currentEditor(db, cookies);
		const data = await request.formData();
		const values = {
			name: editor ? editor.name : text(data, 'name'),
			title: text(data, 'title'),
			grade: text(data, 'grade'),
			powers: text(data, 'powers'),
			conditions: text(data, 'conditions'),
			identity: text(data, 'identity'),
			note: text(data, 'note'),
			credit: text(data, 'credit'),
			year: text(data, 'year'),
			sources: text(data, 'sources'),
			left: text(data, 'left'),
			right: text(data, 'right')
		};
		const refuse = (message: string, status = 400) => fail(status, { message, values });
		// Honeypot field, as on the archive's contribution forms.
		if (String(data.get('website') ?? '')) return refuse('The submission could not be accepted.');
		if (values.name.length < 2 || values.name.length > 80)
			return refuse('Please give your name (2 to 80 characters).');
		if (values.title.length < 3 || values.title.length > 160)
			return refuse('Give the family a name of 3 to 160 characters, such as “Sastry (5, 1, 5)”.');
		if (values.grade !== 'family' && values.grade !== 'elliptic')
			return refuse('Say whether it is a parametric family or a family on an elliptic curve.');
		if (values.identity.length < 3 || values.identity.length > 12000)
			return refuse('The identity is required, in TeX, up to 12,000 characters.');
		if (values.identity.includes('$') || values.conditions.includes('$'))
			return refuse('Write the identity and the conditions in TeX without dollar signs.');
		if (values.conditions.length > 4000 || values.note.length > 12000)
			return refuse('The conditions or the remarks are too long.');
		// A research note is published only with its sources filled in.
		if (!values.sources)
			return refuse('Say where the family is published or discussed, or that it is your own.');
		if (values.credit.length > 300 || values.year.length > 120)
			return refuse('The credit or the year is too long.');

		const shape = readShape(values.powers, values.left, values.right);
		if (typeof shape === 'string') return refuse(shape);
		const input = {
			title: values.title,
			body: familyMarkdown(values),
			sources: values.sources,
			further: '',
			comment: 'Submitted'
		};
		const problem = validatePostInput('note', input);
		if (problem) return refuse(problem);

		const pending = await db
			.prepare(
				`SELECT COUNT(*) AS n FROM posts p JOIN post_parameterizations pp ON pp.post_id = p.id
				 WHERE p.state = 'pending'`
			)
			.first<{ n: number }>();
		if (!editor && (pending?.n ?? 0) >= PENDING_FAMILIES_LIMIT)
			return refuse(
				'Too many parameterizations are waiting for review. Please try again later.',
				429
			);

		// A free address: every family's starts with "family-".
		const base = `family-${slugify(values.title)}`.slice(0, 70).replace(/-+$/, '');
		let slug = base;
		for (let attempt = 2; attempt < 50; attempt += 1) {
			if (!(await db.prepare('SELECT 1 FROM posts WHERE slug = ?').bind(slug).first())) break;
			slug = `${base}-${attempt}`;
		}
		const post = await db
			.prepare(
				`INSERT INTO posts (slug, kind, state, submitted_by)
				 VALUES (?, 'note', ?, ?) RETURNING id`
			)
			.bind(slug, editor ? 'draft' : 'pending', editor ? null : values.name)
			.first<{ id: number }>();
		await saveRevision(
			db,
			post!.id,
			{ editorId: editor?.id ?? null, name: values.name },
			editor ? { ...input, comment: 'Created' } : input
		);
		await saveParameterization(db, post!.id, values.grade, [shape]);
		if (editor) {
			notify(event, {
				subject: `Parameterization added as a draft: ${values.title}`,
				by: editor.name,
				path: `/research/${slug}/`,
				details: ['It is a draft until an editor publishes it.']
			});
			redirect(303, `/research/${slug}/`);
		}
		notify(event, {
			subject: `Parameterization submitted for review: ${values.title}`,
			by: `${values.name} (visitor)`,
			path: `/research/${slug}/`,
			details: ['It is waiting as "pending"; sign in as an editor to see and publish it.']
		});
		return { submitted: true };
	}
};
