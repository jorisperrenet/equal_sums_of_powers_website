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
//     Fewer terms than the smallest category of the row are always allowed,
//     down to a against a.
//   * The same holds for any number of powers, so the limit grows steadily:
//     k = 1, 2, 3, 4, 5 allows 2 + 3 + 4 = 9 more terms than k = 5. No side has
//     more than MAX_TERMS terms.

//   * Some systems of powers have so many solutions in their largest shapes that
//     listing them says nothing: a search to a modest bound finds thousands.
//     Those shapes are refused (TOO_PLENTIFUL below), with or without k = 1.

export const MAX_TERMS = 60;
// The multigrade table takes solutions from this largest power on.
export const MIN_TABLE_POWER = 5;
// Below it, a largest power is taken only when it is listed here, with the
// shapes allowed: for each number of terms a, the fewest and the most terms b.
//
// Third powers: 2 against 3 or 4 terms. One term against any number is
// impossible when the squares and the cubes both agree (the cubes of smaller
// terms sum to less), and so is 2 against 2. An exhaustive search of December
// 2026 found 22 solutions of k = 2, 3 with 2 against 3 terms up to 4000 and 412
// with 2 against 4 up to 1100. With 3 against 3 terms it found 5,619 up to
// 4000, too many to list: that shape takes no new solutions, and the ones
// stored before stay. From 3 against 4 terms on they come in hundreds, as do
// those of k = 1, 2, 3, whose smallest shape that is.
export const SMALL_POWER_TERMS: Record<number, Record<number, [number, number]>> = {
	3: { 2: [3, 4] }
};

// Shapes refused although the rule above allows them, by the powers besides
// k = 1 the solution holds for, exactly those and no others. A search of
// December 2026 found 38,000 solutions in them: 13,872 for k = 1, 3, 5 with 4
// against 4 terms alone, and 14,233 for k = 2, 4, 6 with 6 against 6. For
// k = 2, 4, 6 with 4 against 4 and 5 against 5 terms it found 3,858 more, most
// of them members of one family (Chernick's). The solutions stored in a
// refused shape before stay listed.
const TOO_PLENTIFUL: Record<string, (a: number, b: number) => boolean> = {
	'2,6': (a, b) => a + b === 8 || a + b === 9,
	'3,5': (a, b) => (a === 4 && b === 4) || a + b === 9,
	'2,4,6': (a, b) => (a === b && (a === 4 || a === 5)) || (a + b >= 11 && a + b <= 13)
};

// Whether a against b terms is a refused shape for a solution that holds for
// exactly these powers.
export function tooPlentiful(powers: number[], a: number, b: number) {
	const system = [...new Set(powers)]
		.filter((power) => power > 1)
		.sort((left, right) => left - right)
		.join(',');
	return TOO_PLENTIFUL[system]?.(a, b) ?? false;
}

// Shapes that take new solutions only below a largest term, by the powers in
// stored form ("1s" for a power that holds only with signs) and the numbers of
// terms. k = ±1, 2, ±3, 4, 6 with 5 against 5 terms has a parametric family since
// December 2026 (migration 0014), which gives as many solutions as one cares to
// compute; those it gives with all terms below 50,000 are listed (migration
// 0015), beside the solutions with all terms up to 200 stored before. The larger
// solutions stored stay.
export const SHAPE_TERM_CAPS: { exponents: string; a: number; b: number; cap: bigint }[] = [
	{ exponents: '1s,2,3s,4,6', a: 5, b: 5, cap: 200n }
];

// The cap of a shape, or undefined. `exponents` is the stored form with or
// without its outer commas.
export function shapeTermCap(exponents: string, a: number, b: number) {
	const powers = exponents.replace(/^,|,$/g, '');
	return SHAPE_TERM_CAPS.find(
		(entry) => entry.exponents === powers && entry.a === a && entry.b === b
	)?.cap;
}

// What a multigrade whose largest term is `largest` is told when its shape has a
// cap and the term reaches it, or null.
export function cappedShape(exponents: string, a: number, b: number, largest: bigint) {
	const cap = shapeTermCap(exponents, a, b);
	if (cap === undefined || largest < cap) return null;
	return `Multigrades for these powers with ${a} against ${b} terms are taken only with all terms below ${cap.toLocaleString('en-US')}: a parametric family gives infinitely many larger ones.`;
}

// The caps that apply to a selection of the Multigrade page: the shapes with
// these numbers of terms whose powers that hold as written include every picked
// power.
export function capsOfSelection(picked: number[], a: number, b: number) {
	return SHAPE_TERM_CAPS.filter((entry) => {
		const plain = entry.exponents
			.split(',')
			.filter((token) => !token.endsWith('s'))
			.map(Number);
		return entry.a === a && entry.b === b && picked.every((power) => plain.includes(power));
	});
}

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
	if (tooPlentiful(powers, a, b)) return false;
	const small = SMALL_POWER_TERMS[Math.max(...powers)];
	if (small) return a in small && b >= small[a][0] && b <= small[a][1];
	const edge = edgeOf(edges, Math.max(...powers), a);
	if (!edge) return false;
	const extra = extraTerms(powers);
	if (edge.beyond && !extra) return false;
	// A solution for several powers may have fewer terms than the smallest
	// category of its row: it is the harder find.
	return (extra > 0 || b >= edge.from) && b - edge.to <= extra;
}

// The shapes the picked powers allow, for the grid of the Multigrade page: for
// each a, the first and last b. The largest power picked sets the fewest terms.
// The refused shapes lie within these rows; shapeAllowed tells them apart.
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
