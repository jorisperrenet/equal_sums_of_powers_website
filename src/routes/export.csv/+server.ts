import type { D1Database } from '@cloudflare/workers-types';
import type { RequestHandler } from './$types';
import { ELLIPTIC_FAMILY_CATEGORY, formatFamilies, isFamilyLabel } from '$lib/elliptic-family';
import { formatIdentity, type IdentityShape } from '$lib/identity';
import { createQueryCache } from '$lib/server/cache';
import { REFERENCE_LINK_ORDER, foldReferences, type ReferenceLink } from '$lib/row-references';

type CategoryRow = IdentityShape & {
	id: string;
	format: 'equality' | 'near_miss' | 'target';
};

type ExportRow = {
	id: string;
	left_terms: string;
	right_terms: string;
	username: string;
	discovered_at: string;
	tool_name: string | null;
	family_k: string | null;
};

type ResourceRow = {
	id: number;
	title: string;
	url: string;
};

function csvCell(value: string) {
	return `"${value.replaceAll('"', '""')}"`;
}

function csvRow(values: string[]) {
	return values.map(csvCell).join(',');
}

function dateOnly(value: string) {
	return value.slice(0, 10);
}

export const GET: RequestHandler = async ({ platform, url }) => {
	const db = platform?.env.DB as D1Database | undefined;
	if (!db) return new Response('The database is not available.', { status: 503 });

	const categoryId = url.searchParams.get('category') ?? '';
	const category = await db
		.prepare('SELECT id, exponent, left_count, right_count, format FROM categories WHERE id = ?')
		.bind(categoryId)
		.first<CategoryRow>();
	if (!category) return new Response('Unknown category.', { status: 404 });

	const sort =
		url.searchParams.get('sort') === 'date'
			? 'date'
			: category.format === 'target'
				? 'n'
				: 'highest';
	// Same index-backed orderings as the leaderboard page (migration 0023).
	const order =
		sort === 'n'
			? "CAST(json_extract(s.right_terms, '$[0]') AS INTEGER) ASC, s.discovered_at ASC, s.id ASC"
			: sort === 'highest'
				? 's.max_term ASC, s.discovered_at ASC, s.id ASC'
				: 's.discovered_at DESC, s.id DESC';
	// Like the leaderboard, ?k=n/m or ?k=a=b keeps one elliptic family.
	const hasFamilies = category.id === ELLIPTIC_FAMILY_CATEGORY;
	const requestedFamily = url.searchParams.get('k');
	const family =
		hasFamilies && requestedFamily && isFamilyLabel(requestedFamily) ? requestedFamily : null;
	const [familyCondition, familyBindings] =
		family === null ? ['', []] : ['AND s.family_k IS NOT NULL AND s.family_k = ?', [family]];
	const cached = createQueryCache(platform, url.origin);
	// Like the leaderboard page: one row per reference link, folded afterwards,
	// with the titles taken from the reference list instead of a join per row.
	const results = await cached(
		`export/${category.id}/${sort}${family ? `/k=${family}` : ''}`,
		async () => {
			const joined = await db
				.prepare(
					`SELECT s.id, s.left_terms, s.right_terms, contributor.name AS username,
				 s.discovered_at, s.tool_text AS tool_name, s.family_k,
				 str.resource_id AS reference_id, str.role AS reference_role
				 FROM submissions s
				 JOIN contributors contributor ON contributor.id = s.contributor_id
				 LEFT JOIN submission_resources str ON str.submission_id = s.id
				 WHERE s.category_id = ? ${familyCondition} ORDER BY ${order}, ${REFERENCE_LINK_ORDER}`
				)
				.bind(category.id, ...familyBindings)
				.all<ExportRow & ReferenceLink>();
			return { results: foldReferences(joined.results) };
		}
	);
	// The same query and cache entry as the reference list of the pages.
	const references = await cached('references', () =>
		db.prepare(`SELECT id, title, url FROM resources ORDER BY id ASC`).all<ResourceRow>()
	);
	const referenceById = new Map(references.results.map((reference) => [reference.id, reference]));
	const cite = (id: number) => {
		const reference = referenceById.get(id);
		return reference ? `${reference.title || 'Tool / source'} — ${reference.url}` : '';
	};

	const rows = [
		csvRow(['Identity', ...(hasFamilies ? ['Family'] : []), 'Contributor', 'Date', 'Tools/Source'])
	];
	for (const result of results.results) {
		// Tools first (or the free-text tool when there is no tool reference), then sources.
		const tool = [
			...(result.tool_reference_ids.length > 0
				? result.tool_reference_ids.map(cite)
				: [result.tool_name ?? '']),
			...result.source_reference_ids.map(cite)
		]
			.filter(Boolean)
			.join('; ');
		rows.push(
			csvRow([
				formatIdentity(result.left_terms, result.right_terms, category),
				...(hasFamilies ? [result.family_k ? formatFamilies(result.family_k) : ''] : []),
				result.username,
				dateOnly(result.discovered_at),
				tool
			])
		);
	}

	return new Response(`${rows.join('\r\n')}\r\n`, {
		headers: {
			'content-type': 'text/csv; charset=utf-8',
			'content-disposition': `attachment; filename="${category.id}${family ? `-k-${family.replace('/', '-')}` : ''}-leaderboard.csv"`,
			'cache-control': 'public, max-age=300'
		}
	});
};
