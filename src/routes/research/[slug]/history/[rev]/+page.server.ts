import { error, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { notify } from '$lib/server/notify';
import { diffLines } from '$lib/diff';
import { titleText } from '$lib/markdown';
import {
	loadRevision,
	requireEditorAndPost,
	requireVisiblePost,
	saveRevision,
	type RevisionRow
} from '$lib/server/research';

function fullText(revision: RevisionRow | null): string {
	if (!revision) return '';
	return [
		`# ${revision.title}`,
		'',
		revision.body,
		'',
		'## Sources and credits',
		revision.sources,
		'',
		'## Further reading',
		revision.further
	].join('\n');
}

export const load: PageServerLoad = async (event) => {
	const { params } = event;
	const { db, post } = await requireVisiblePost(event, params.slug);
	const revision = await loadRevision(db, Number(params.rev));
	if (!revision || revision.post_id !== post.id) error(404, 'Revision not found');
	const previous = await db
		.prepare('SELECT * FROM post_revisions WHERE post_id = ? AND id < ? ORDER BY id DESC LIMIT 1')
		.bind(post.id, revision.id)
		.first<RevisionRow>();
	return {
		post,
		revision: {
			id: revision.id,
			title: titleText(revision.title),
			author_name: revision.author_name,
			comment: revision.comment,
			created_at: revision.created_at
		},
		isCurrent: revision.id === post.current_revision_id,
		hasPrevious: Boolean(previous),
		diff: diffLines(fullText(previous ?? null), fullText(revision))
	};
};

export const actions: Actions = {
	// Restoring saves the old text as a new revision, so nothing is lost.
	restore: async (event) => {
		const { db, editor, post } = await requireEditorAndPost(event, event.params.slug);
		const revision = await loadRevision(db, Number(event.params.rev));
		if (!revision || revision.post_id !== post.id) error(404, 'Revision not found');
		await saveRevision(
			db,
			post.id,
			{ editorId: editor.id, name: editor.name },
			{
				title: titleText(revision.title),
				body: revision.body,
				sources: revision.sources,
				further: revision.further,
				comment: `Restored the version of ${revision.created_at} by ${revision.author_name}`.slice(
					0,
					300
				)
			}
		);
		notify(event, {
			subject: `Restored an earlier version: ${titleText(revision.title)}`,
			by: editor.name,
			path: `/research/${post.slug}/history/`,
			details: [`Version of ${revision.created_at} by ${revision.author_name}`]
		});
		redirect(303, `/research/${post.slug}/`);
	}
};
