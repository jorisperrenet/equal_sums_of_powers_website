// Which numbers of terms a multigrade may have.
//
// THE RULE IS NOT FINAL. It lives here alone so that it can change without
// touching the database or the pages.
//
// A multigrade holds for several powers; its largest power sets the grid.
//   * k = 1 does not count as a power. A solution that holds for one power, with
//     or without k = 1, gets the shapes the site has as categories of that power.
//   * Each further power j besides k = 1 allows j more terms on the longer side:
//     k = 2, 6 allows two more than k = 6, k = 4, 6 four more and k = 2, 4, 6 six
//     more. A higher power is the harder condition, so it buys more terms.
//   * The same holds for any number of powers, so the limit grows steadily:
//     k = 1, 2, 3, 4, 5 allows 2 + 3 + 4 = 9 more terms than k = 5. No side has
//     more than MAX_TERMS terms.

export const MAX_TERMS = 60;
// The multigrade table takes solutions from this largest power on.
export const MIN_TABLE_POWER = 5;
// Below it, a largest power is taken only when it is listed here, with the
// shapes allowed: for each number of terms a, the fewest and the most terms b.
//
// Third powers: 2 against 3 or 4 terms, and 3 against 3. One term against any
// number is impossible when the squares and the cubes both agree (the cubes of
// smaller terms sum to less), and so is 2 against 2. An exhaustive search finds
// k = 2, 3 rare in the allowed shapes: 2 solutions with 2 against 3 terms up to
// 600, 14 with 2 against 4 up to 100, 38 with 3 against 3 up to 300. From 3
// against 4 terms on they come in hundreds, as do those of k = 1, 2, 3, whose
// smallest shape that is.
export const SMALL_POWER_TERMS: Record<number, Record<number, [number, number]>> = {
	3: { 2: [3, 4], 3: [3, 3] }
};

// Per power and per number of terms a on the shorter side: the fewest and the
// most terms b the site has an (unconditioned) equality category for.
export type CategoryEdges = Record<number, Record<number, [number, number]>>;

export function categoryEdges(
	categories: { exponent: number; left_count: number; right_count: number }[]
): CategoryEdges {
	const edges: CategoryEdges = {};
	for (const { exponent, left_count: a, right_count: b } of categories) {
		const row = ((edges[exponent] ??= {})[a] ??= [b, b]);
		row[0] = Math.min(row[0], b);
		row[1] = Math.max(row[1], b);
	}
	return edges;
}

// For a terms under this largest power: the fewest terms b, the most terms b a
// category has, and whether a lies beyond the categories' last row. Beyond it
// the edge goes on one step per row, and b starts at a.
function edgeOf(edges: CategoryEdges, top: number, a: number) {
	const rows = edges[top];
	if (!rows) return null;
	const last = Math.max(...Object.keys(rows).map(Number));
	if (a <= last && rows[a]) return { from: rows[a][0], to: rows[a][1], beyond: false };
	return { from: a, to: rows[last][1] - (a - last), beyond: true };
}

// The terms the powers below the largest allow beyond the categories' edge.
export function extraTerms(powers: number[]) {
	const top = Math.max(...powers);
	return powers.filter((power) => power > 1 && power < top).reduce((sum, power) => sum + power, 0);
}

// Whether a solution that holds for these powers may have a against b terms
// (a ≤ b).
export function shapeAllowed(edges: CategoryEdges, powers: number[], a: number, b: number) {
	if (a < 1 || b < a || b > MAX_TERMS) return false;
	const small = SMALL_POWER_TERMS[Math.max(...powers)];
	if (small) return a in small && b >= small[a][0] && b <= small[a][1];
	const edge = edgeOf(edges, Math.max(...powers), a);
	if (!edge) return false;
	const extra = extraTerms(powers);
	if (edge.beyond && !extra) return false;
	return b >= edge.from && b - edge.to <= extra;
}

// The shapes the picked powers allow, for the grid of the Multigrade page: for
// each a, the first and last b. The largest power picked sets the fewest terms.
export function gridRows(edges: CategoryEdges, picked: number[]): Map<number, [number, number]> {
	const rows = new Map<number, [number, number]>();
	const top = Math.max(...picked);
	const small = SMALL_POWER_TERMS[top];
	if (small) {
		for (const [a, range] of Object.entries(small)) rows.set(Number(a), range);
		return rows;
	}
	const extra = extraTerms(picked);
	for (let a = 1; a <= MAX_TERMS && edges[top]; a += 1) {
		const edge = edgeOf(edges, top, a)!;
		const to = Math.min(edge.to + extra, MAX_TERMS);
		if (to >= edge.from && !(edge.beyond && !extra)) rows.set(a, [edge.from, to]);
	}
	return rows;
}

// Whether the multigrade table takes a solution that holds for these powers
// with a against b terms: a largest power it covers, at least two powers
// besides k = 1, and an allowed shape.
export function tableAccepts(edges: CategoryEdges, powers: number[], a: number, b: number) {
	const top = Math.max(...powers);
	if (top < MIN_TABLE_POWER && !SMALL_POWER_TERMS[top]) return false;
	if (powers.filter((power) => power > 1).length < 2) return false;
	return shapeAllowed(edges, powers, a, b);
}
