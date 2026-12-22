import type { PageServerLoad } from './$types';
import { createQueryCache } from '$lib/server/cache';

type ReferenceRow = {
	id: number;
	title: string;
	url: string;
	usage_count: number;
};

export const load: PageServerLoad = async ({ platform, url }) => {
	const db = platform?.env.DB;
	const cached = createQueryCache(platform, url.origin);
	const references = db
		? await cached('references-page', () =>
				db
					.prepare(
						// Submission citations are counted by triggers (migration 0025). The
						// claim, category and multigrade link tables are small and are each
						// counted in one pass; a count per reference would read them once
						// for every reference.
						`SELECT r.id, r.title, r.url,
				 COALESCE(sc.submission_count, 0) + COALESCE(cr.uses, 0) + COALESCE(gr.uses, 0) +
				 COALESCE(mr.uses, 0) AS usage_count
				 FROM resources r
				 LEFT JOIN resource_submission_counts sc ON sc.resource_id = r.id
				 LEFT JOIN (SELECT resource_id, COUNT(DISTINCT search_claim_id) AS uses
				            FROM search_claim_resources GROUP BY resource_id) cr ON cr.resource_id = r.id
				 LEFT JOIN (SELECT resource_id, COUNT(DISTINCT category_id) AS uses
				            FROM category_resources GROUP BY resource_id) gr ON gr.resource_id = r.id
				 LEFT JOIN (SELECT resource_id, COUNT(DISTINCT multigrade_id) AS uses
				            FROM multigrade_resources GROUP BY resource_id) mr ON mr.resource_id = r.id
				 ORDER BY r.id ASC`
					)
					.all<ReferenceRow>()
			)
		: { results: [] as ReferenceRow[] };

	return { references: references.results };
};
