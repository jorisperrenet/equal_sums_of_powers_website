import type { PageServerLoad } from './$types';
import { titleText } from '$lib/markdown';
import { requireVisiblePost } from '$lib/server/research';

export const load: PageServerLoad = async (event) => {
	const { db, post } = await requireVisiblePost(event, event.params.slug);
	const revisions = await db
		.prepare(
			`SELECT id, author_name, title, comment, created_at, length(body) AS size
			 FROM post_revisions WHERE post_id = ? ORDER BY id DESC`
		)
		.bind(post.id)
		.all<{
			id: number;
			author_name: string;
			title: string;
			comment: string;
			created_at: string;
			size: number;
		}>();
	return {
		post,
		revisions: revisions.results.map((revision) => ({
			...revision,
			title: titleText(revision.title)
		}))
	};
};
