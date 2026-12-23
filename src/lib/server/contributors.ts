import type { D1Database } from '@cloudflare/workers-types';

// The names of the contributors of a page of rows. A page of two hundred
// solutions usually has a handful of contributors, so the names are read once
// per contributor here, where a join would read one row per solution.
export async function contributorNames(db: D1Database, ids: number[]) {
	const names = new Map<number, string>();
	const wanted = [...new Set(ids)];
	for (let start = 0; start < wanted.length; start += 90) {
		const chunk = wanted.slice(start, start + 90);
		const found = await db
			.prepare(`SELECT id, name FROM contributors WHERE id IN (${chunk.map(() => '?').join(', ')})`)
			.bind(...chunk)
			.all<{ id: number; name: string }>();
		for (const { id, name } of found.results) names.set(id, name);
	}
	return names;
}
