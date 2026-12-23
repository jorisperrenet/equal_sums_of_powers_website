import type { D1Database, D1PreparedStatement } from '@cloudflare/workers-types';

// Bookkeeping once per batch (migration 0088).
//
// Every new solution moves a few counters and versions: the count of its
// category, the version of its power, the coverage of its N, the version of
// the site, and for a multigrade the counts behind the grid of the Multigrade
// page and that page's version. Triggers do this per inserted row, so a paste
// of 100 solutions wrote each of them 100 times, and Cloudflare counts every
// one of those rows.
//
// A batch of the Contribute form does it once instead. Its first statement
// sets deferred_bookkeeping.active, which makes those triggers skip; its last
// statements are the ones built here, which add the whole batch to each
// counter, and one that clears the flag. A batch is one transaction: either
// all of it happens or none of it, and nothing else ever sees the flag set.
//
// What is counted here must stay exactly what the triggers of migration 0088
// count for the same rows. scripts/check-database.mjs compares every counter
// with the solutions themselves.

export type AddedSubmission = {
	categoryId: string;
	exponent: number;
	leftCount: number;
	rightCount: number;
	format: 'equality' | 'target' | 'near_miss' | undefined;
	// The right side as stored, "[N]" for an integer-target category.
	rightTerms: string;
	// The lower powers the solution also holds for, ",1s,2,", or null.
	alsoExponents: string | null;
};

export type AddedMultigrade = {
	exponent: number;
	leftCount: number;
	rightCount: number;
	// Every power it holds for, the largest last: ",1,2,6,".
	exponents: string;
};

// Whether the database has migration 0088. Before it the triggers count.
export async function bookkeepingIsDeferrable(db: D1Database) {
	try {
		await db.prepare('SELECT active FROM deferred_bookkeeping WHERE id = 1').first();
		return true;
	} catch {
		return false;
	}
}

function tally<T>(items: T[], key: (item: T) => string) {
	const counts = new Map<string, { item: T; count: number }>();
	for (const item of items) {
		const entry = counts.get(key(item)) ?? { item, count: 0 };
		entry.count += 1;
		counts.set(key(item), entry);
	}
	return [...counts.values()];
}

// The statement that opens a batch and the statements that close it.
export function deferredBookkeeping(
	db: D1Database,
	submissions: AddedSubmission[],
	multigrades: AddedMultigrade[]
): { before: D1PreparedStatement[]; after: D1PreparedStatement[] } {
	const after: D1PreparedStatement[] = [];

	// The number of solutions of each category.
	for (const { item, count } of tally(submissions, (row) => row.categoryId)) {
		after.push(
			db
				.prepare('UPDATE categories SET submission_count = submission_count + ? WHERE id = ?')
				.bind(count, item.categoryId)
		);
	}

	// The version and the number of solutions of each power; when these are a
	// power's first solutions, every power's version rises (the bar of powers
	// shows which powers have solutions).
	for (const { item, count } of tally(submissions, (row) => String(row.exponent))) {
		after.push(
			db
				.prepare(
					`UPDATE power_versions SET version = version + 1, solution_count = solution_count + ?
					 WHERE exponent = ?`
				)
				.bind(count, item.exponent),
			db
				.prepare(
					`UPDATE power_versions SET version = version + 1
					 WHERE (SELECT solution_count FROM power_versions WHERE exponent = ?) = ?`
				)
				.bind(item.exponent, count)
		);
	}

	// The number of solutions of each N of an integer-target category.
	const targets = submissions.filter((row) => row.format === 'target');
	for (const { item, count } of tally(
		targets,
		(row) => `${row.categoryId}\u0000${row.rightTerms}`
	)) {
		after.push(
			db
				.prepare(
					`INSERT INTO target_coverage (category_id, n, solution_count)
					 VALUES (?, CAST(json_extract(?, '$[0]') AS INTEGER), ?)
					 ON CONFLICT (category_id, n)
					 DO UPDATE SET solution_count = solution_count + excluded.solution_count`
				)
				.bind(item.categoryId, item.rightTerms, count)
		);
	}

	// The counts behind the grid of the Multigrade page: the multigrades without
	// a category, and the solutions of an equality category that also hold for a
	// lower power. Both are keyed as in multigrade_powers.
	const groups = [
		...multigrades.map((row) => ({
			exponent: row.exponent,
			leftCount: row.leftCount,
			rightCount: row.rightCount,
			powers: row.exponents
		})),
		...submissions
			.filter((row) => row.alsoExponents !== null && row.format === 'equality')
			.map((row) => ({
				exponent: row.exponent,
				leftCount: row.leftCount,
				rightCount: row.rightCount,
				powers: `${row.alsoExponents}${row.exponent},`
			}))
	];
	for (const { item, count } of tally(
		groups,
		(row) => `${row.exponent}/${row.leftCount}/${row.rightCount}/${row.powers}`
	)) {
		after.push(
			db
				.prepare(
					`INSERT INTO multigrade_groups (exponent, left_count, right_count, powers, count)
					 VALUES (?, ?, ?, ?, ?)
					 ON CONFLICT (exponent, left_count, right_count, powers)
					 DO UPDATE SET count = count + excluded.count`
				)
				.bind(item.exponent, item.leftCount, item.rightCount, item.powers, count)
		);
	}
	if (groups.length) {
		after.push(
			db.prepare(`UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'`)
		);
	}

	if (submissions.length || multigrades.length) {
		after.push(db.prepare('UPDATE site_version SET version = version + 1 WHERE id = 1'));
	}
	after.push(db.prepare('UPDATE deferred_bookkeeping SET active = 0 WHERE id = 1'));

	return {
		before: [db.prepare('UPDATE deferred_bookkeeping SET active = 1 WHERE id = 1')],
		after
	};
}
