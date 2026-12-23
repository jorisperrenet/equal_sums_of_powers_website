import { fail, type RequestEvent } from '@sveltejs/kit';
import type { D1Database } from '@cloudflare/workers-types';
import { notify } from '$lib/server/notify';
import { validateHttpUrl, validateUsername } from '$lib/server/validation';

// Search claims: contributor-reported ranges that a finished search covered.
// The page /research/search-coverage/ lists them and takes new ones; a category page
// shows its own.

// The same number as in the trigger search_claims_maximum_rows (migration 0049).
export const SEARCH_CLAIM_LIMIT = 500;

export type SearchClaimRow = {
	id: string;
	category_id: string;
	username: string;
	lower_radius: string;
	upper_radius: string;
	search_type: 'exhaustive' | 'partial';
	tool_name: string;
	tool_url: string | null;
	tool_reference_id: number | null;
	comment: string | null;
	created_at: string;
};

// Every claim, newest first, with its tool as a reference when it has a link.
export function loadSearchClaims(db: D1Database) {
	return db
		.prepare(
			`SELECT c.id, c.category_id, contributor.name AS username, c.lower_radius, c.upper_radius, c.search_type,
			 COALESCE(r.title, c.tool_text, '') AS tool_name, r.url AS tool_url,
			 r.id AS tool_reference_id, c.comment, c.created_at
			 FROM search_claims c
			 JOIN contributors contributor ON contributor.id = c.contributor_id
			 LEFT JOIN search_claim_resources cr ON cr.search_claim_id = c.id
			 LEFT JOIN resources r ON r.id = cr.resource_id
			 ORDER BY c.created_at DESC LIMIT ${SEARCH_CLAIM_LIMIT}`
		)
		.all<SearchClaimRow>();
}

// What a category page shows of its own claims: how many there are, and the
// widest range searched exhaustively from zero. Read through the index on the
// category, so the other claims are not touched.
export function loadCategoryClaims(db: D1Database, categoryId: string) {
	return db
		.prepare(
			`SELECT c.search_type, c.lower_radius, c.upper_radius, contributor.name AS username
			 FROM search_claims c
			 JOIN contributors contributor ON contributor.id = c.contributor_id
			 WHERE c.category_id = ?`
		)
		.bind(categoryId)
		.all<Pick<SearchClaimRow, 'search_type' | 'lower_radius' | 'upper_radius' | 'username'>>();
}

// The form action that records a claim.
export async function claimSearch(event: RequestEvent) {
	const { request, platform } = event;
	const db = platform?.env.DB;
	if (!db) {
		return fail(503, {
			kind: 'claim' as const,
			message: 'The database is not available in this environment.'
		});
	}

	const data = await request.formData();
	const categoryId = String(data.get('category') ?? '');
	const username = String(data.get('username') ?? '').trim();
	const rawLowerRadius = String(data.get('lowerRadius') ?? '')
		.trim()
		.replaceAll(',', '');
	const rawUpperRadius = String(data.get('upperRadius') ?? '')
		.trim()
		.replaceAll(',', '');
	const searchType = String(data.get('searchType') ?? '');
	const toolName = String(data.get('toolName') ?? '').trim();
	const toolUrl = String(data.get('toolUrl') ?? '').trim();
	const comment = String(data.get('comment') ?? '').trim();
	const website = String(data.get('claimWebsite') ?? '');
	const claimValues = {
		kind: 'claim' as const,
		categoryId,
		username,
		lowerRadius: rawLowerRadius,
		upperRadius: rawUpperRadius,
		searchType,
		toolName,
		toolUrl,
		comment
	};

	if (website) return fail(400, { ...claimValues, message: 'The claim could not be accepted.' });
	const usernameError = validateUsername(username);
	if (usernameError) return fail(400, { ...claimValues, message: usernameError });
	if (!/^\d{1,50}$/.test(rawLowerRadius) || BigInt(rawLowerRadius) < 0n) {
		return fail(400, { ...claimValues, message: 'Enter a non-negative lower radius.' });
	}
	if (!/^\d{1,50}$/.test(rawUpperRadius) || BigInt(rawUpperRadius) < 1n) {
		return fail(400, { ...claimValues, message: 'Enter a positive upper radius.' });
	}
	if (BigInt(rawLowerRadius) >= BigInt(rawUpperRadius)) {
		return fail(400, {
			...claimValues,
			message: 'The lower radius must be below the upper radius.'
		});
	}
	if (searchType !== 'exhaustive' && searchType !== 'partial') {
		return fail(400, { ...claimValues, message: 'Choose a valid search type.' });
	}
	if (toolName.length < 2 || toolName.length > 80) {
		return fail(400, { ...claimValues, message: 'Name the tool or program in 2–80 characters.' });
	}
	if (comment.length > 500) {
		return fail(400, { ...claimValues, message: 'Keep the search notes to 500 characters.' });
	}
	if (toolUrl.length > 300) {
		return fail(400, { ...claimValues, message: 'The tool link is too long.' });
	}
	const toolUrlError = validateHttpUrl(toolUrl);
	if (toolUrlError) return fail(400, { ...claimValues, message: toolUrlError });
	const category = await db
		.prepare('SELECT id FROM categories WHERE id = ?')
		.bind(categoryId)
		.first<{ id: string }>();
	if (!category) return fail(400, { ...claimValues, message: 'Choose a valid category.' });
	const claimCount = await db
		.prepare('SELECT COUNT(*) AS count FROM search_claims')
		.first<{ count: number }>();
	if (Number(claimCount?.count ?? 0) >= SEARCH_CLAIM_LIMIT) {
		return fail(409, {
			...claimValues,
			message: `The search coverage archive has reached its limit of ${SEARCH_CLAIM_LIMIT} claims.`
		});
	}

	const normalizedLowerRadius = BigInt(rawLowerRadius).toString();
	const normalizedUpperRadius = BigInt(rawUpperRadius).toString();
	try {
		const claimId = crypto.randomUUID();
		const statements = [
			db.prepare('INSERT OR IGNORE INTO contributors (name) VALUES (?)').bind(username),
			db
				.prepare(
					`INSERT INTO search_claims
				 (id, category_id, contributor_id, lower_radius, upper_radius,
				  search_type, tool_text, comment)
				 SELECT ?, ?, id, ?, ?, ?, ?, ? FROM contributors WHERE name = ?`
				)
				.bind(
					claimId,
					categoryId,
					normalizedLowerRadius,
					normalizedUpperRadius,
					searchType,
					toolUrl ? null : toolName,
					comment || null,
					username
				)
		];
		if (toolUrl) {
			statements.push(
				db
					.prepare(`INSERT OR IGNORE INTO resources (title, url) VALUES (?, ?)`)
					.bind(toolName, toolUrl),
				db
					.prepare(
						`INSERT INTO search_claim_resources (search_claim_id, resource_id)
						 SELECT ?, id FROM resources WHERE url = ?`
					)
					.bind(claimId, toolUrl)
			);
		}
		await db.batch(statements);
	} catch (error) {
		if (error instanceof Error && /search coverage limit reached/i.test(error.message)) {
			return fail(409, {
				...claimValues,
				message: `The search coverage archive has reached its limit of ${SEARCH_CLAIM_LIMIT} claims.`
			});
		}
		if (error instanceof Error && /unique/i.test(error.message)) {
			return fail(409, { ...claimValues, message: 'That search claim is already recorded.' });
		}
		throw error;
	}

	notify(event, {
		subject: `Search claim on (${categoryId.replaceAll('-', ',')})`,
		by: `${username} (visitor)`,
		path: '/research/search-coverage/',
		details: [
			`Range: ${normalizedLowerRadius} to ${normalizedUpperRadius} (${searchType})`,
			toolName && `Tool: ${toolName} ${toolUrl}`,
			comment && `Comment: ${comment.slice(0, 500)}`
		]
	});

	return {
		kind: 'claim' as const,
		success: true,
		message: 'Search coverage claim published.',
		categoryId
	};
}
