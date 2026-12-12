import { error, fail } from '@sveltejs/kit';
import type { Actions } from './$types';
import { notify } from '$lib/server/notify';
import {
	BODY_LIMIT,
	PENDING_LIMIT,
	saveRevision,
	slugify,
	validatePostInput
} from '$lib/server/research';

export const actions: Actions = {
	default: async (event) => {
		const { request, platform } = event;
		const db = platform?.env.DB;
		if (!db) error(503, 'The database is not available.');
		const data = await request.formData();
		const name = String(data.get('name') ?? '').trim();
		const title = String(data.get('title') ?? '').trim();
		const body = String(data.get('body') ?? '').replace(/\r\n/g, '\n');
		const sources = String(data.get('sources') ?? '').trim();
		const values = { name, title, body, sources };
		// Honeypot field, as on the archive's contribution forms.
		if (String(data.get('website') ?? '')) {
			return fail(400, { message: 'The submission could not be accepted.', values });
		}
		if (name.length < 2 || name.length > 80) {
			return fail(400, { message: 'Please give your name (2 to 80 characters).', values });
		}
		const input = { title, body, sources, further: '', comment: 'Submitted' };
		const problem = validatePostInput('problem', input);
		if (problem) return fail(400, { message: problem, values });
		const pending = await db
			.prepare("SELECT COUNT(*) AS n FROM posts WHERE state = 'pending'")
			.first<{ n: number }>();
		if ((pending?.n ?? 0) >= PENDING_LIMIT) {
			return fail(429, {
				message: 'Too many submissions are waiting for review. Please try again later.',
				values
			});
		}
		// Find a free address based on the title.
		const base = slugify(title).slice(0, 70) || 'problem';
		let slug = base.length >= 3 ? base : `problem-${base}`;
		for (let attempt = 2; attempt < 50; attempt += 1) {
			if (!(await db.prepare('SELECT 1 FROM posts WHERE slug = ?').bind(slug).first())) break;
			slug = `${base}-${attempt}`;
		}
		const post = await db
			.prepare(
				`INSERT INTO posts (slug, kind, state, problem_status, submitted_by)
				 VALUES (?, 'problem', 'pending', 'open', ?) RETURNING id`
			)
			.bind(slug, name)
			.first<{ id: number }>();
		await saveRevision(db, post!.id, { editorId: null, name }, input);
		notify(event, {
			subject: `Open problem submitted for review: ${title}`,
			by: `${name} (visitor)`,
			path: `/research/${slug}/`,
			details: ['It is waiting as "pending"; sign in as an editor to see and publish it.']
		});
		return { submitted: true, limit: BODY_LIMIT.problem };
	}
};
