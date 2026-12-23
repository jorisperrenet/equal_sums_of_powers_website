import type { D1Database } from '@cloudflare/workers-types';
import type { RequestHandler } from './$types';
import { ELLIPTIC_FAMILY_CATEGORY, formatFamilies, isFamilyLabel } from '$lib/elliptic-family';
import { formatIdentity, type IdentityShape } from '$lib/identity';
import { formatAlso, isAlsoToken, parseAlso } from '$lib/multigrade';
import { powerOfCategory } from '$lib/server/power-version';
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
	also_exponents: string | null;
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
			? "CAST(json_extract(s.right_terms, '$[0]') AS INTEGER) ASC, s.max_term ASC, s.discovered_at ASC, s.id ASC"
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
	// Like the leaderboard, ?also=2,6 keeps the identities that also hold for
	// those lower exponents (src/lib/multigrade.ts).
	const also =
		category.format === 'equality'
			? [...new Set((url.searchParams.get('also') ?? '').split(',').filter(isAlsoToken))]
			: [];
	const alsoCondition = also.map(() => 'AND s.also_exponents LIKE ?').join(' ');
	const alsoBindings = also.map((token) => `%,${token},%`);
	// Kept under the version of the category's power, like its pages.
	const cached = createQueryCache(platform, url.origin, powerOfCategory(category.id));
	// Like the leaderboard page: one row per reference link, folded afterwards,
	// with the titles taken from the reference list instead of a join per row.
	const results = await cached(
		`export/${category.id}/${sort}${family ? `/k=${family}` : ''}${also.length ? `/also=${also.join(',')}` : ''}`,
		async () => {
			const joined = await db
				.prepare(
					`SELECT s.id, s.left_terms, s.right_terms, contributor.name AS username,
				 s.discovered_at, s.tool_text AS tool_name, s.family_k, s.also_exponents,
				 str.resource_id AS reference_id, str.role AS reference_role
				 FROM submissions s
				 JOIN contributors contributor ON contributor.id = s.contributor_id
				 LEFT JOIN submission_resources str ON str.submission_id = s.id
				 WHERE s.category_id = ? ${familyCondition} ${alsoCondition} ORDER BY ${order}, ${REFERENCE_LINK_ORDER}`
				)
				.bind(category.id, ...familyBindings, ...alsoBindings)
				.all<ExportRow & ReferenceLink>();
			return { results: foldReferences(joined.results) };
		}
	);
	// The same query and cache entry as the reference list of the pages, kept
	// under the version of the references (migration 0092).
	const references = await createQueryCache(
		platform,
		url.origin,
		'references'
	)('references', () =>
		db.prepare(`SELECT id, title, url FROM resources ORDER BY id ASC`).all<ResourceRow>()
	);
	const referenceById = new Map(references.results.map((reference) => [reference.id, reference]));
	const cite = (id: number) => {
		const reference = referenceById.get(id);
		return reference ? `${reference.title || 'Tool / source'} — ${reference.url}` : '';
	};

	// The column is there whenever some identity of the category has a lower exponent.
	const hasAlso = results.results.some((result) => result.also_exponents) || also.length > 0;
	const rows = [
		csvRow([
			'Identity',
			...(hasFamilies ? ['Family'] : []),
			...(hasAlso ? ['Also holds for'] : []),
			'Contributor',
			'Date',
			'Tools/Source'
		])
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
				...(hasAlso ? [parseAlso(result.also_exponents).map(formatAlso).join(', ')] : []),
				result.username,
				dateOnly(result.discovered_at),
				tool
			])
		);
	}

	return new Response(`${rows.join('\r\n')}\r\n`, {
		headers: {
			'content-type': 'text/csv; charset=utf-8',
			'content-disposition': `attachment; filename="${category.id}${family ? `-k-${family.replace('/', '-')}` : ''}${also.length ? `-also-${also.join('-')}` : ''}-leaderboard.csv"`,
			'cache-control': 'public, max-age=300'
		}
	});
};
