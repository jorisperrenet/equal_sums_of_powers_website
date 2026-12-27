import type { PageServerLoad } from './$types';
import type { D1Database } from '@cloudflare/workers-types';
import { createQueryCache } from '$lib/server/cache';
import { titleText } from '$lib/markdown';
import { summaryOf } from '$lib/server/rendering';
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
	revision_id: number;
	title_html: string | null;
	excerpt_html: string | null;
	render_version: number | null;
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

// How many parameterizations there are, in all and per largest power, for the
// links to their list: one read of the shapes of the visible families.
async function familyCounts(db: D1Database, visible: string) {
	const shapes = await db
		.prepare(
			`SELECT s.post_id, s.powers FROM parameterization_shapes s
			 JOIN posts p ON p.id = s.post_id WHERE ${visible} AND s.finite = 0`
		)
		.all<{ post_id: number; powers: string }>()
		.then(
			(rows) => rows.results,
			// Before migration 0089 there are none.
			() => []
		);
	const largest = new Map<number, number>();
	for (const shape of shapes) {
		const power = Math.max(
			...shape.powers
				.split(',')
				.filter(Boolean)
				.map((power) => Number.parseInt(power, 10))
		);
		largest.set(shape.post_id, Math.max(largest.get(shape.post_id) ?? 0, power));
	}
	const powers: Record<number, number> = {};
	for (const power of largest.values()) powers[power] = (powers[power] ?? 0) + 1;
	return { count: largest.size, powers };
}

export const load: PageServerLoad = async ({ platform, cookies, locals, url }) => {
	const db = platform?.env.DB;
	if (!db) return { posts: [] };
	const editor = await currentEditor(db, cookies);
	// Editors also see drafts and pending submissions.
	const visible = editor ? '1 = 1' : "p.state = 'published'";
	// Parameterizations are research pages too (migration 0089), but they have
	// their own list, /research/parameterizations/, so they are left out here;
	// before that migration the table is missing and nothing is left out.
	const listPosts = (withoutFamilies: boolean) =>
		db
			.prepare(
				`SELECT p.id, p.slug, p.kind, p.state, p.problem_status, p.submitted_by, p.published_at,
				        p.created_at, r.title, r.created_at AS edited_at, substr(r.body, 1, 2000) AS excerpt,
				        r.id AS revision_id, r.title_html, r.excerpt_html, r.render_version,
				        (SELECT COUNT(*) FROM post_revisions x WHERE x.post_id = p.id) AS revisions,
				        (length(r.body) - length(replace(r.body, '**Open problem', ''))) / 14 AS open_problems,
				        instr(r.body, '## Open questions') > 0 AS has_open_index
				 FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
				 WHERE ${visible}
				   ${withoutFamilies ? 'AND p.id NOT IN (SELECT post_id FROM post_parameterizations)' : ''}
				 ORDER BY COALESCE(p.published_at, p.created_at) DESC
				 LIMIT 500`
			)
			.all<ListRow>();
	const researchCached = createQueryCache(platform, url.origin, 'research');
	// The list and the powers of each page's categories: both change only with
	// the research pages, and for visitors they are kept with the other such
	// results (and as one stored row, src/lib/server/cache.ts).
	const loadLists = async () => {
		const [posts, links] = await Promise.all([
			listPosts(true).catch(() => listPosts(false)),
			db
				.prepare(
					`SELECT pc.post_id, c.exponent
					 FROM post_categories pc JOIN categories c ON c.id = pc.category_id`
				)
				.all<{ post_id: number; exponent: number }>()
		]);
		return { posts: posts.results, links: links.results };
	};
	const [{ posts, links }, families] = await Promise.all([
		editor ? loadLists() : researchCached('research-index', loadLists),
		// For visitors the counts are kept with the other results that change
		// only with the research pages; an editor reads them live.
		editor
			? familyCounts(db, visible)
			: researchCached('parameterization-counts', () => familyCounts(db, visible))
	]);

	const exponentsOf = new Map<number, number[]>();
	for (const link of links) {
		exponentsOf.set(link.post_id, [...(exponentsOf.get(link.post_id) ?? []), link.exponent]);
	}

	// The typeset titles and excerpts are most of this page. Like the text of an
	// article, they are written into the response by src/hooks.server.ts in
	// place of a marker, so that they are not also sent as data for the browser
	// (which made the page three times as large).
	const typeset: Record<string, string> = {};
	locals.researchHtml = typeset;

	return {
		parameterizationCount: families.count,
		parameterizationPowers: families.powers,
		posts: posts.map((post) => {
			const plain = titleText(post.title);
			const { titleHtml, excerptHtml } = summaryOf(db, platform?.ctx, post);
			typeset[`title-${post.id}`] = titleHtml;
			typeset[`excerpt-${post.id}`] = excerptHtml;
			return {
				id: post.id,
				slug: post.slug,
				kind: post.kind,
				state: post.state,
				problem_status: post.problem_status,
				submitted_by: post.submitted_by,
				published_at: post.published_at,
				created_at: post.created_at,
				title: post.title,
				edited_at: post.edited_at,
				revisions: post.revisions,
				open_problems: post.open_problems,
				has_open_index: post.has_open_index,
				excerpt: `<!--research:excerpt-${post.id}-->`,
				titleHtml: `<!--research:title-${post.id}-->`,
				titleText: plain,
				group: groupOf(exponentsOf.get(post.id) ?? [], plain)
			};
		})
	};
};
