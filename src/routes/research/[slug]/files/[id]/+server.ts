import { error } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { requireVisiblePost } from '$lib/server/research';

// Attached source files are served as plain text and never executed or
// rendered as HTML.
export const GET: RequestHandler = async (event) => {
	const { params } = event;
	const { db, post } = await requireVisiblePost(event, params.slug);
	const file = await db
		.prepare(
			'SELECT filename, content FROM post_files WHERE id = ? AND post_id = ? AND removed_at IS NULL'
		)
		.bind(Number(params.id), post.id)
		.first<{ filename: string; content: string }>();
	if (!file) error(404, 'File not found');
	return new Response(file.content, {
		headers: {
			'content-type': 'text/plain; charset=utf-8',
			'content-disposition': `inline; filename="${file.filename}"`,
			'x-content-type-options': 'nosniff',
			'content-security-policy': "default-src 'none'"
		}
	});
};
