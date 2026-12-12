import type { PageServerLoad } from './$types';
import { renderExcerpt, renderTitle, titleText } from '$lib/markdown';
import { currentEditor, type Kind } from '$lib/server/research';

type ListRow = {
	id: number;
	slug: string;
	kind: Kind;
	state: string;
	problem_status: string | null;
	submitted_by: string | null;
	published_at: string | null;
	created_at: string;
	title: string;
	edited_at: string;
	excerpt: string;
	revisions: number;
	// Open problems stated in the text (it labels each one "**Open problem"),
	// and whether the text ends with an "Open questions" index to link to.
	open_problems: number;
	has_open_index: number;
};

// Posts are grouped by the power they are about: the exponent of their
// categories when those span at most two powers, otherwise the first "(k,"
// in the title; anything else is a general topic. Nine and above share a group.
function groupOf(exponents: number[], title: string): number {
	const distinct = [...new Set(exponents)].sort((a, b) => a - b);
	let exponent = 0;
	if (distinct.length >= 1 && distinct.length <= 2) exponent = distinct[0];
	else if (!distinct.length) {
		// No category: the first "(k," in the title, else the first power written in it.
		const superscript = title.match(/[⁴⁵⁶⁷⁸⁹]/)?.[0];
		exponent = Number(
			title.match(/\((\d+),/)?.[1] ?? (superscript ? '⁰¹²³⁴⁵⁶⁷⁸⁹'.indexOf(superscript) : 0)
		);
	}
	return exponent >= 9 ? 9 : exponent;
}

export const load: PageServerLoad = async ({ platform, cookies }) => {
	const db = platform?.env.DB;
	if (!db) return { posts: [] };
	const editor = await currentEditor(db, cookies);
	// Editors also see drafts and pending submissions.
	const visible = editor ? '1 = 1' : "p.state = 'published'";
	const [posts, links] = await Promise.all([
		db
			.prepare(
				`SELECT p.id, p.slug, p.kind, p.state, p.problem_status, p.submitted_by, p.published_at,
				        p.created_at, r.title, r.created_at AS edited_at, substr(r.body, 1, 2000) AS excerpt,
				        (SELECT COUNT(*) FROM post_revisions x WHERE x.post_id = p.id) AS revisions,
				        (length(r.body) - length(replace(r.body, '**Open problem', ''))) / 14 AS open_problems,
				        instr(r.body, '## Open questions') > 0 AS has_open_index
				 FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
				 WHERE ${visible}
				 ORDER BY COALESCE(p.published_at, p.created_at) DESC
				 LIMIT 500`
			)
			.all<ListRow>(),
		db
			.prepare(
				`SELECT pc.post_id, c.exponent
				 FROM post_categories pc JOIN categories c ON c.id = pc.category_id`
			)
			.all<{ post_id: number; exponent: number }>()
	]);

	const exponentsOf = new Map<number, number[]>();
	for (const link of links.results) {
		exponentsOf.set(link.post_id, [...(exponentsOf.get(link.post_id) ?? []), link.exponent]);
	}

	return {
		posts: posts.results.map((post) => {
			const plain = titleText(post.title);
			return {
				...post,
				excerpt: renderExcerpt(post.excerpt, 170),
				titleHtml: renderTitle(post.title),
				titleText: plain,
				group: groupOf(exponentsOf.get(post.id) ?? [], plain)
			};
		})
	};
};
