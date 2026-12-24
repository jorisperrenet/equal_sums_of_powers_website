import { error, fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { indexNow } from '$lib/server/indexnow';
import { notify } from '$lib/server/notify';
import { renderMarkdown, renderTitle, titleText } from '$lib/markdown';
import { cachedCategoryPaths, renderedPage } from '$lib/server/rendering';
import { createQueryCache } from '$lib/server/cache';
import { parameterizationOf } from '$lib/server/parameterizations';
import {
	FILES_PER_POST,
	FILE_LIMIT,
	KIND_LABEL,
	loadCategoryPaths,
	loadRelatedPosts,
	loadRevision,
	requireEditorAndPost,
	requireVisiblePost
} from '$lib/server/research';

type FileRow = {
	id: number;
	filename: string;
	size: number;
	author_name: string;
	created_at: string;
};

export const load: PageServerLoad = async (event) => {
	const { db, editor, post } = await requireVisiblePost(event, event.params.slug);
	if (!post.current_revision_id) error(404, 'Page not found');
	const revision = await loadRevision(db, post.current_revision_id);
	if (!revision) error(404, 'Page not found');
	const [contributors, files, categories, count] = await Promise.all([
		db
			.prepare(
				`SELECT author_name FROM post_revisions WHERE post_id = ?
				 GROUP BY author_name ORDER BY MIN(id)`
			)
			.bind(post.id)
			.all<{ author_name: string }>(),
		db
			.prepare(
				`SELECT id, filename, length(content) AS size, author_name, created_at
				 FROM post_files WHERE post_id = ? AND removed_at IS NULL ORDER BY id`
			)
			.bind(post.id)
			.all<FileRow>(),
		db
			.prepare(
				`SELECT c.id, c.exponent, c.left_count, c.right_count, c.notation
				 FROM post_categories pc JOIN categories c ON c.id = pc.category_id
				 WHERE pc.post_id = ? ORDER BY c.exponent, c.left_count, c.right_count`
			)
			.bind(post.id)
			.all<{
				id: string;
				exponent: number;
				left_count: number;
				right_count: number;
				notation: string | null;
			}>(),
		db
			.prepare('SELECT COUNT(*) AS n FROM post_revisions WHERE post_id = ?')
			.bind(post.id)
			.first<{ n: number }>()
	]);
	const [page, related, parameterization] = await Promise.all([
		renderedPage(
			db,
			event.platform?.ctx,
			revision,
			cachedCategoryPaths(db, event.platform, event.url.origin)
		),
		loadRelatedPosts(db, post.id, editor !== null),
		// Its grade and shapes when the page is a parameterization (migration 0089).
		post.kind === 'note' ? parameterizationOf(db, post.id) : null
	]);
	const familyPaths = parameterization
		? await createQueryCache(
				event.platform,
				event.url.origin,
				'categories'
			)('category-paths', () => loadCategoryPaths(db))
		: {};
	// The HTML itself travels outside the page data (see src/hooks.server.ts).
	event.locals.researchHtml = {
		html: page.html,
		sources: page.sourcesHtml,
		further: page.furtherHtml
	};
	return {
		post,
		kindLabel: KIND_LABEL[post.kind],
		parameterization: parameterization && {
			grade: parameterization.grade,
			shapes: parameterization.shapes.map((shape) => ({
				...shape,
				noteHtml: shape.note.trim() ? renderMarkdown(shape.note).html : '',
				// The categories of the archive this shape gives solutions of.
				categories: shape.powers
					.filter((power) => !shape.signed?.includes(power))
					.map((power) => `${power}-${shape.left}-${shape.right}`)
					.filter((id) => familyPaths[id])
					.map((id) => ({ id, path: familyPaths[id] }))
			}))
		},
		title: titleText(revision.title),
		titleHtml: renderTitle(revision.title),
		headings: page.meta.headings,
		hasSources: page.sourcesHtml !== '',
		hasFurther: page.furtherHtml !== '',
		related,
		editedAt: revision.created_at,
		contributors: contributors.results.map((row) => row.author_name),
		files: files.results,
		categories: categories.results,
		revisionCount: count?.n ?? 1,
		description: page.meta.description
	};
};

const SOURCE_EXTENSIONS =
	/\.(py|c|h|cpp|cc|hpp|rs|go|java|js|mjs|ts|gp|sage|m|nb|wl|magma|jl|hs|f90|f|pl|rb|sh|sql|txt|md|csv|json|tex)$/i;

export const actions: Actions = {
	// Publish, return to draft, or (admins) hide.
	state: async (event) => {
		const { request } = event;
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const state = String((await request.formData()).get('state') ?? '');
		if (!['draft', 'published'].includes(state)) return fail(400, { message: 'Unknown state.' });
		if (state === 'published' && post.kind === 'note') {
			const revision = await loadRevision(db, post.current_revision_id!);
			if (!revision?.sources.trim()) {
				return fail(400, {
					message: 'A note needs its “Sources and credits” filled in before it can be published.'
				});
			}
		}
		await db
			.prepare(
				`UPDATE posts SET state = ?,
				   published_at = CASE WHEN ? = 'published' THEN COALESCE(published_at, CURRENT_TIMESTAMP) ELSE published_at END
				 WHERE id = ?`
			)
			.bind(state, state, post.id)
			.run();
		notify(event, {
			subject: `${state === 'published' ? 'Published' : 'Unpublished'}: /research/${post.slug}/`,
			by: editor.name,
			path: `/research/${post.slug}/`,
			details: [`State: ${post.state} → ${state}`]
		});
		indexNow(event, [`/research/${post.slug}/`, '/research/']);
		redirect(303, `/research/${post.slug}/`);
	},
	status: async (event) => {
		const { request } = event;
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		if (post.kind !== 'problem') error(404, 'Page not found');
		const status = String((await request.formData()).get('status') ?? '');
		if (!['open', 'partial', 'solved'].includes(status))
			return fail(400, { message: 'Unknown status.' });
		await db
			.prepare('UPDATE posts SET problem_status = ? WHERE id = ?')
			.bind(status, post.id)
			.run();
		notify(event, {
			subject: `Problem marked ${status}: /research/${post.slug}/`,
			by: editor.name,
			path: `/research/${post.slug}/`
		});
		redirect(303, `/research/${post.slug}/`);
	},
	upload: async (event) => {
		const { request } = event;
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const file = (await request.formData()).get('file');
		if (!(file instanceof File) || !file.size)
			return fail(400, { message: 'Choose a file first.' });
		const filename = file.name.replace(/[^A-Za-z0-9._-]+/g, '_').slice(-120);
		if (!SOURCE_EXTENSIONS.test(filename)) {
			return fail(400, {
				message:
					'Only source code and plain text files can be attached (for example .py, .c, .rs, .gp, .txt).'
			});
		}
		if (file.size > FILE_LIMIT) return fail(400, { message: 'Files are limited to 1 MB.' });
		const content = await file.text();
		if (content.includes('\u0000') || content.length > FILE_LIMIT) {
			return fail(400, { message: 'That does not look like a text file.' });
		}
		const existing = await db
			.prepare('SELECT COUNT(*) AS n FROM post_files WHERE post_id = ? AND removed_at IS NULL')
			.bind(post.id)
			.first<{ n: number }>();
		if ((existing?.n ?? 0) >= FILES_PER_POST) {
			return fail(400, { message: `A page can have at most ${FILES_PER_POST} files.` });
		}
		await db
			.prepare(
				'INSERT INTO post_files (post_id, filename, content, editor_id, author_name) VALUES (?, ?, ?, ?, ?)'
			)
			.bind(post.id, filename, content, editor.id, editor.name)
			.run();
		notify(event, {
			subject: `File attached: ${filename} on /research/${post.slug}/`,
			by: editor.name,
			path: `/research/${post.slug}/`,
			details: [`${content.length.toLocaleString('en')} characters`]
		});
		redirect(303, `/research/${post.slug}/`);
	},
	removeFile: async (event) => {
		const { request } = event;
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const id = Number((await request.formData()).get('id'));
		await db
			.prepare('UPDATE post_files SET removed_at = CURRENT_TIMESTAMP WHERE id = ? AND post_id = ?')
			.bind(id, post.id)
			.run();
		notify(event, {
			subject: `File removed from /research/${post.slug}/`,
			by: editor.name,
			path: `/research/${post.slug}/`
		});
		redirect(303, `/research/${post.slug}/`);
	}
};
