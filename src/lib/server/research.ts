import { error, type Cookies } from '@sveltejs/kit';
import type { D1Database } from '@cloudflare/workers-types';
import { RENDER_VERSION } from '$lib/render-core';
import { renderTitle } from '$lib/markdown';

export const TOKEN_COOKIE = 'research_editor';

export const KINDS = ['note', 'news', 'problem'] as const;
export type Kind = (typeof KINDS)[number];

export const KIND_LABEL: Record<Kind, string> = {
	note: 'Note',
	news: 'News',
	problem: 'Open problem'
};

// Character limits; the database CHECKs allow the largest of these.
export const BODY_LIMIT: Record<Kind, number> = { note: 200_000, news: 20_000, problem: 20_000 };
export const SOURCES_LIMIT = 50_000;
export const FILE_LIMIT = 1_000_000;
export const FILES_PER_POST = 20;
export const PENDING_LIMIT = 50;

export type Editor = { id: number; name: string };

export type PostRow = {
	id: number;
	slug: string;
	kind: Kind;
	state: 'draft' | 'pending' | 'published';
	problem_status: 'open' | 'partial' | 'solved' | null;
	submitted_by: string | null;
	current_revision_id: number | null;
	created_at: string;
	published_at: string | null;
};

export type RevisionRow = {
	id: number;
	post_id: number;
	editor_id: number | null;
	author_name: string;
	title: string;
	body: string;
	sources: string;
	further: string;
	comment: string;
	created_at: string;
};

export async function hashToken(token: string): Promise<string> {
	const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(token));
	return [...new Uint8Array(digest)].map((byte) => byte.toString(16).padStart(2, '0')).join('');
}

export async function findEditorByToken(db: D1Database, token: string): Promise<Editor | null> {
	if (!token || token.length < 20 || token.length > 200) return null;
	const editor = await db
		.prepare('SELECT id, name FROM editors WHERE token_hash = ? AND revoked_at IS NULL')
		.bind(await hashToken(token))
		.first<Editor>();
	return editor ?? null;
}

export async function currentEditor(
	db: D1Database | undefined,
	cookies: Cookies
): Promise<Editor | null> {
	const token = cookies.get(TOKEN_COOKIE);
	if (!db || !token) return null;
	return findEditorByToken(db, token);
}

export function slugify(text: string): string {
	return text
		.toLowerCase()
		.normalize('NFKD')
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-+|-+$/g, '')
		.slice(0, 80)
		.replace(/-+$/, '');
}

// Slugs that would collide with the section's own routes.
const RESERVED_SLUGS = new Set(['new', 'login', 'submit-problem', 'history', 'edit', 'files']);

export function validateSlug(slug: string): string | null {
	if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(slug) || slug.length < 3 || slug.length > 80) {
		return 'The address may use lowercase letters, digits and hyphens (3 to 80 characters).';
	}
	if (RESERVED_SLUGS.has(slug)) return 'That address is reserved.';
	return null;
}

export type PostInput = {
	title: string;
	body: string;
	sources: string;
	further: string;
	comment: string;
};

export function validatePostInput(kind: Kind, input: PostInput): string | null {
	if (input.title.length < 3 || input.title.length > 200) {
		return 'The title needs 3 to 200 characters.';
	}
	if (!input.body.trim()) return 'The text is empty.';
	if (input.body.length > BODY_LIMIT[kind]) {
		return `The text is ${input.body.length.toLocaleString('en')} characters; the limit is ${BODY_LIMIT[kind].toLocaleString('en')}.`;
	}
	if (input.sources.length > SOURCES_LIMIT || input.further.length > SOURCES_LIMIT) {
		return `Sources and further reading are limited to ${SOURCES_LIMIT.toLocaleString('en')} characters each.`;
	}
	if (input.comment.length > 300) return 'The edit summary is limited to 300 characters.';
	return null;
}

export function readPostInput(data: FormData): PostInput {
	const text = (name: string) => String(data.get(name) ?? '').replace(/\r\n/g, '\n');
	return {
		title: text('title').trim(),
		body: text('body'),
		sources: text('sources').trim(),
		further: text('further').trim(),
		comment: text('comment').trim()
	};
}

export async function loadPost(db: D1Database, slug: string): Promise<PostRow | null> {
	return (
		(await db.prepare('SELECT * FROM posts WHERE slug = ?').bind(slug).first<PostRow>()) ?? null
	);
}

export async function loadRevision(db: D1Database, id: number): Promise<RevisionRow | null> {
	return (
		(await db.prepare('SELECT * FROM post_revisions WHERE id = ?').bind(id).first<RevisionRow>()) ??
		null
	);
}

// Drafts and pending submissions are visible to editors only.
export function canView(post: PostRow, editor: Editor | null): boolean {
	return post.state === 'published' || editor !== null;
}

type Locals = { platform: Readonly<App.Platform> | undefined; cookies: Cookies };

// For actions and pages that only editors may use: the database and the
// signed-in editor, or a 403.
export async function requireEditor({ platform, cookies }: Locals) {
	const db = platform?.env.DB;
	if (!db) error(503, 'The database is not available.');
	const editor = await currentEditor(db, cookies);
	if (!editor) error(403, 'Sign in as an editor first.');
	return { db, editor };
}

// The same, plus the post with the given address, or a 404.
export async function requireEditorAndPost(locals: Locals, slug: string) {
	const { db, editor } = await requireEditor(locals);
	const post = await loadPost(db, slug);
	if (!post) error(404, 'Page not found');
	return { db, editor, post };
}

// For public pages: the database, the editor if signed in, and the post if
// this visitor may see it, or a 404.
export async function requireVisiblePost({ platform, cookies }: Locals, slug: string) {
	const db = platform?.env.DB;
	if (!db) error(503, 'The database is not available.');
	const editor = await currentEditor(db, cookies);
	const post = await loadPost(db, slug);
	if (!post || !canView(post, editor)) error(404, 'Page not found');
	return { db, editor, post };
}

export async function saveRevision(
	db: D1Database,
	postId: number,
	author: { editorId: number | null; name: string },
	input: PostInput
): Promise<number> {
	const inserted = await db
		.prepare(
			`INSERT INTO post_revisions (post_id, editor_id, author_name, title, body, sources, further, comment)
			 VALUES (?, ?, ?, ?, ?, ?, ?, ?) RETURNING id`
		)
		.bind(
			postId,
			author.editorId,
			author.name,
			input.title,
			input.body,
			input.sources,
			input.further,
			input.comment
		)
		.first<{ id: number }>();
	const revisionId = inserted!.id;
	await db
		.prepare('UPDATE posts SET current_revision_id = ? WHERE id = ?')
		.bind(revisionId, postId)
		.run();
	return revisionId;
}

export async function setCategories(db: D1Database, postId: number, raw: string): Promise<void> {
	const wanted = [
		...new Set(
			raw
				.split(/[\s,;]+/)
				.map((part) => part.trim())
				.filter(Boolean)
		)
	].slice(0, 30);
	await db.prepare('DELETE FROM post_categories WHERE post_id = ?').bind(postId).run();
	for (const id of wanted) {
		await db
			.prepare(
				`INSERT OR IGNORE INTO post_categories (post_id, category_id)
				 SELECT ?, id FROM categories WHERE id = ?`
			)
			.bind(postId, id)
			.run();
	}
}

// Paths of the archive's equality categories, keyed "k,m,n", so that a
// category written in a post can link to its page.
export async function loadCategoryPaths(db: D1Database): Promise<Record<string, string>> {
	const rows = await db
		.prepare(
			`SELECT id, exponent, left_count, right_count FROM categories
			 WHERE format = 'equality' AND id = exponent || '-' || left_count || '-' || right_count`
		)
		.all<{ id: string; exponent: number; left_count: number; right_count: number }>();
	const paths: Record<string, string> = {};
	for (const row of rows.results) {
		paths[`${row.exponent},${row.left_count},${row.right_count}`] = categoryPath(row);
	}
	return paths;
}

function ordinalSuffix(value: number): string {
	const tens = value % 100;
	if (tens >= 11 && tens <= 13) return 'th';
	return ['th', 'st', 'nd', 'rd'][value % 10] ?? 'th';
}

export function categoryPath(category: { id: string; exponent: number }): string {
	return `/${category.exponent}${ordinalSuffix(category.exponent)}-powers/${category.id}/`;
}

export type RelatedPost = {
	slug: string;
	kind: Kind;
	title: string;
	titleHtml: string;
	problem_status: string | null;
	shared: number;
};

// Other posts tagged with at least one of this post's categories, those
// sharing the most categories first. Visitors see published posts only.
// Lists show a post's title as HTML: the stored one when it is current
// (migration 0051), otherwise rendered now.
type StoredTitle = { title_html: string | null; render_version: number | null };

function withTitleHtml<T extends { title: string } & StoredTitle>(row: T) {
	const { title_html, render_version, ...rest } = row;
	return {
		...rest,
		titleHtml:
			render_version === RENDER_VERSION && title_html !== null ? title_html : renderTitle(row.title)
	};
}

export async function loadRelatedPosts(
	db: D1Database,
	postId: number,
	includeDrafts: boolean
): Promise<RelatedPost[]> {
	const rows = await db
		.prepare(
			`SELECT p.slug, p.kind, r.title, p.problem_status, COUNT(*) AS shared,
			        r.title_html, r.render_version
			 FROM post_categories mine
			 JOIN post_categories other ON other.category_id = mine.category_id AND other.post_id <> mine.post_id
			 JOIN posts p ON p.id = other.post_id
			 JOIN post_revisions r ON r.id = p.current_revision_id
			 WHERE mine.post_id = ? AND (p.state = 'published' OR ?)
			 GROUP BY p.id
			 ORDER BY shared DESC, p.kind, r.title
			 LIMIT 24`
		)
		.bind(postId, includeDrafts ? 1 : 0)
		.all<Omit<RelatedPost, 'titleHtml'> & StoredTitle>();
	return rows.results.map(withTitleHtml);
}

// Published posts tagged with one archive category, for the category's page.
export async function loadPostsForCategory(
	db: D1Database,
	categoryId: string
): Promise<Pick<RelatedPost, 'slug' | 'kind' | 'title' | 'titleHtml' | 'problem_status'>[]> {
	const rows = await db
		.prepare(
			`SELECT p.slug, p.kind, r.title, p.problem_status, r.title_html, r.render_version
			 FROM post_categories pc
			 JOIN posts p ON p.id = pc.post_id
			 JOIN post_revisions r ON r.id = p.current_revision_id
			 WHERE pc.category_id = ? AND p.state = 'published'
			 ORDER BY p.kind, r.title
			 LIMIT 40`
		)
		.bind(categoryId)
		.all<Pick<RelatedPost, 'slug' | 'kind' | 'title' | 'problem_status'> & StoredTitle>();
	return rows.results.map(withTitleHtml);
}
