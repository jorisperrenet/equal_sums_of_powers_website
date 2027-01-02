// Which numbers of terms a multigrade may have.
//
// It lives here alone so that it can change without touching the database or
// the pages.
//
// A multigrade holds for several powers; its largest power k sets the grid.
//   * A solution that holds for one power, with or without k = 1, gets the
//     shapes the site has as categories of that power.
//   * With further powers, a against b terms (a <= b) are allowed when
//       a + b <= B + round(0.7 * B * 0.6^(a - 1)) + extra,
//     and every category shape of k stays allowed. B is the balanced total of
//     the categories of k (balancedTotal below: 36 for k = 19), and the middle
//     term is a bonus for lopsided shapes that falls off as the categories' own
//     edge does (25, 15, 9, 5, 3, 2, 1 terms for k = 19). So the edge is one
//     curve per power, with no stairs, and fewer terms are always allowed, down
//     to a against a.
//   * extra counts the powers besides k and k = 1, from the largest down, each
//     at 0.6 of the one before, and takes 0.7 of the sum, rounded up: k = 3, 19
//     gives 3, k = 1, 3, 5, ..., 17 gives 0.7 * (15 + 0.6 * 13 + 0.36 * 11 + ...),
//     22 terms. A search finds a long chain of powers far more cheaply than one
//     term per unit of power, helped by congruences such as i^19 = i^3 modulo
//     2, 3, 5 and 17, so each further power counts less.
//   * No side has more than MAX_TERMS terms.
//
// The rule replaced, on 31 December 2026, one that followed the categories row
// by row and added every further power j in full. The solutions stored under it
// that it no longer takes stay listed; the Multigrade page marks their shapes
// closed.
//
//   * Some systems of powers have so many solutions in their largest shapes that
//     listing them says nothing: a search to a modest bound finds thousands.
//     Those shapes are refused (TOO_PLENTIFUL below), with or without k = 1.
//     k = 2, 4 with 3 against 3 terms was one of them until 2 January 2027; it
//     takes solutions below a cap instead (SHAPE_TERM_CAPS, migration 0064).

export const MAX_TERMS = 60;
// The weight of the further powers, the factor between one and the next, and
// the bonus for lopsided shapes, as a share of B and the factor per row.
export const EXTRA_WEIGHT = 0.7;
export const EXTRA_DECAY = 0.6;
export const LOPSIDED_SHARE = 0.7;
export const LOPSIDED_DECAY = 0.6;
// Third powers take only the shapes listed here: for each number of terms a,
// the fewest and the most terms b.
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
// of them members of one family (Chernick's). For k = 2, 4 with 3 against 3
// terms an exhaustive search of 31 December 2026 found 26 up to 30: any two
// triples a, b, a + b with the same a^2 + ab + b^2 give one, so they grow without
// end. The solutions stored in a refused shape before stay listed.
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
// terms. k = 2, 4, 6; ±1, 3 with 5 against 5 terms has a parametric family since
// December 2026 (migration 0014), which gives as many solutions as one cares to
// compute; those it gives with all terms below 50,000 are listed (migration
// 0015), beside the solutions with all terms up to 200 stored before. The larger
// solutions stored stay.
//
// The shapes after it have parametric families too, those of the research pages:
// the members a search of 2 January 2027 found below each cap are listed
// (migrations 0057 and 0058), and the shape takes new solutions only below it.
export const SHAPE_TERM_CAPS: { exponents: string; a: number; b: number; cap: bigint }[] = [
	{ exponents: '1s,2,3s,4,6', a: 5, b: 5, cap: 200n },
	{ exponents: '1s,2,3s,4,5s', a: 4, b: 6, cap: 1000n },
	{ exponents: '1s,2,3s,5s', a: 4, b: 4, cap: 200n },
	{ exponents: '1s,2,4', a: 2, b: 3, cap: 1000n },
	{ exponents: '1s,2,4', a: 3, b: 4, cap: 1000n },
	{ exponents: '1s,2,4', a: 4, b: 4, cap: 100n },
	{ exponents: '1s,3s,4', a: 3, b: 3, cap: 10n ** 15n },
	{ exponents: '1s,3s,4', a: 4, b: 4, cap: 10n ** 12n },
	// And these, from the search of all families of 2 January 2027 (migration 0058).
	{ exponents: '1s,2,3s,5s', a: 5, b: 5, cap: 1000n },
	{ exponents: '1s,2,4,6,8', a: 7, b: 7, cap: 1000n },
	{ exponents: '1,3,5', a: 5, b: 5, cap: 300n },
	{ exponents: '1,2,3,4,5,6,7,8', a: 9, b: 9, cap: 1000n },
	{ exponents: '1,2,3,5', a: 5, b: 5, cap: 1000n },
	{ exponents: '1,2,4', a: 3, b: 4, cap: 1000n },
	{ exponents: '1s,2,3s,4,6', a: 6, b: 6, cap: 1000n },
	{ exponents: '1s,2,3s,4,5s', a: 5, b: 6, cap: 60n },
	{ exponents: '1,2,4,6,8', a: 7, b: 7, cap: 1000n },
	{ exponents: '1,2,4', a: 4, b: 4, cap: 100n },
	{ exponents: '2,4', a: 4, b: 4, cap: 50n },
	{ exponents: '1,3,5', a: 3, b: 5, cap: 1000n },
	{ exponents: '1,2,3,4,5', a: 5, b: 6, cap: 300n },
	{ exponents: '2,4', a: 2, b: 3, cap: 10n ** 6n },
	// And these, chosen later that day (migration 0059).
	{ exponents: '1,3,5,7', a: 5, b: 5, cap: 3000n },
	{ exponents: '1,3,5,7', a: 6, b: 6, cap: 1000n },
	{ exponents: '1,3,5,7', a: 7, b: 7, cap: 1000n },
	{ exponents: '1,3,5,7', a: 5, b: 7, cap: 3000n },
	{ exponents: '1,3,5,7', a: 6, b: 8, cap: 1000n },
	{ exponents: '1,3,5,7', a: 4, b: 6, cap: 10000n },
	{ exponents: '1,3,5', a: 4, b: 6, cap: 500n },
	{ exponents: '1,3,5,7,9,11', a: 12, b: 12, cap: 3000n },
	{ exponents: '1,3,5,7,9', a: 10, b: 10, cap: 200000n },
	{ exponents: '1,3,5,7,9', a: 9, b: 11, cap: 10n ** 6n },
	{ exponents: '1s,2,5s', a: 4, b: 4, cap: 10n ** 6n },
	// And this one (migration 0063).
	{ exponents: '1,3,4', a: 4, b: 4, cap: 10n ** 10n },
	// Reopened with a cap instead of refused (migration 0064): all its solutions
	// below 50, from an exhaustive search, are listed, with and without ±1.
	// The cap reaches the signed shape with ±1 too (capFor).
	{ exponents: '2,4', a: 3, b: 3, cap: 50n }
];

// The cap of a shape, or undefined. `exponents` is the stored form with or
// without its outer commas.
// Whether every power of `small` holds for solutions with the powers of
// `large`: a plain power needs it plain, a signed one takes it either way.
function within(small: string[], large: string[]) {
	return small.every((token) =>
		token.endsWith('s')
			? large.includes(token) || large.includes(token.slice(0, -1))
			: large.includes(token)
	);
}

// Whether solutions with the powers `tokens` are those of a cap on `powers`
// with only signed powers added: the family's solutions fill such a cell (every
// {a, b, a + b} for k = 2, 4 holds for ±1 too), unlike one with a plain power
// added, whose solutions are rarer ones the family does not give.
function withSigns(powers: string[], tokens: string[]) {
	const numbers = powers.map((token) => token.replace('s', ''));
	return (
		within(powers, tokens) &&
		tokens.every((token) => token.endsWith('s') || numbers.includes(token))
	);
}

// The cap that counts for solutions with the powers `tokens` and these numbers
// of terms, or undefined. A cap reaches two ways: down to a part of its powers,
// since the family behind it gives infinitely many solutions there too, and up
// to its powers with signed ones added (withSigns). The
// cap on exactly these powers counts first, else the one on the nearest set of
// powers (the largest cap when several are as near).
function capFor(tokens: string[], a: number, b: number) {
	let best: (typeof SHAPE_TERM_CAPS)[number] | undefined;
	let bestDistance = Infinity;
	for (const entry of SHAPE_TERM_CAPS) {
		if (entry.a !== a || entry.b !== b) continue;
		const powers = entry.exponents.split(',');
		if (!within(tokens, powers) && !withSigns(powers, tokens)) continue;
		// The cap on exactly these powers, as written, comes before any other.
		const exact =
			powers.length === tokens.length && within(powers, tokens) && within(tokens, powers);
		const distance = exact ? -1 : Math.abs(powers.length - tokens.length);
		if (distance < bestDistance || (distance === bestDistance && best && entry.cap > best.cap)) {
			best = entry;
			bestDistance = distance;
		}
	}
	return best;
}

export function shapeTermCap(exponents: string, a: number, b: number) {
	return capFor(exponents.replace(/^,|,$/g, '').split(','), a, b)?.cap;
}

// What a multigrade whose largest term is `largest` is told when its shape has a
// cap and the term reaches it, or null.
export function cappedShape(exponents: string, a: number, b: number, largest: bigint) {
	const cap = shapeTermCap(exponents, a, b);
	if (cap === undefined || largest < cap) return null;
	return `Multigrades for these powers with ${a} against ${b} terms are taken only with all terms below ${cap.toLocaleString('en-US')}: a parametric family gives infinitely many larger ones.`;
}

// The cap that counts for a cell of the Multigrade page, as a list of none or
// one. In the plain view every picked power holds as written; in the signed view
// an odd one may hold only with signs.
export function capsOfSelection(picked: number[], a: number, b: number, signed = false) {
	const tokens = picked.map((power) => (signed && power % 2 ? `${power}s` : `${power}`));
	const entry = capFor(tokens, a, b);
	return entry ? [entry] : [];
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

// Whether a against b terms is a category shape of this largest power.
function categoryShape(edges: CategoryEdges, top: number, a: number, b: number) {
	const row = edges[top]?.[a];
	return !!row && b >= row[0] && b <= row[1];
}

// The balanced total of the categories of a power: the median of a + (most b)
// over their rows from a = 3 on (the lower median), or the total of the last
// row when there is none so far down.
export function balancedTotal(edges: CategoryEdges, top: number) {
	const rows = edges[top];
	if (!rows) return null;
	const totals = Object.entries(rows)
		.filter(([a]) => Number(a) >= 3)
		.map(([a, [, to]]) => Number(a) + to)
		.sort((left, right) => left - right);
	if (totals.length) return totals[Math.floor((totals.length - 1) / 2)];
	const last = Math.max(...Object.keys(rows).map(Number));
	return last + rows[last][1];
}

// The terms the powers below the largest allow beyond the curve of one power:
// from the largest down, each at EXTRA_DECAY of the one before, EXTRA_WEIGHT of
// the sum, rounded up. k = 1 counts nothing.
export function extraTerms(powers: number[]) {
	const top = Math.max(...powers);
	const weighted = [...new Set(powers)]
		.filter((power) => power > 1 && power < top)
		.sort((left, right) => right - left)
		.reduce((sum, power, index) => sum + power * EXTRA_DECAY ** index, 0);
	return weighted ? Math.ceil(EXTRA_WEIGHT * weighted - 1e-9) : 0;
}

// The most terms in all, a + b, for a terms on the shorter side.
export function termLimit(edges: CategoryEdges, powers: number[], a: number) {
	const total = balancedTotal(edges, Math.max(...powers));
	if (total === null) return 0;
	return (
		total + Math.round(LOPSIDED_SHARE * total * LOPSIDED_DECAY ** (a - 1)) + extraTerms(powers)
	);
}

// Whether a solution that holds for these powers may have a against b terms
// (a <= b).
export function shapeAllowed(edges: CategoryEdges, powers: number[], a: number, b: number) {
	if (a < 1 || b < a || b > MAX_TERMS) return false;
	if (tooPlentiful(powers, a, b)) return false;
	const top = Math.max(...powers);
	const small = SMALL_POWER_TERMS[top];
	if (small) return a in small && b >= small[a][0] && b <= small[a][1];
	if (categoryShape(edges, top, a, b)) return true;
	if (!extraTerms(powers)) return false;
	return a + b <= termLimit(edges, powers, a);
}

// Whether a against b terms (a <= b) can hold for m distinct powers at all: a
// solution in positive terms for m powers has at least m terms on its shorter
// side and m + 1 on its longer side. The longer side follows from Proposition 24
// of Melánová, Sturmfels and Winter (arXiv:2106.13981); the research note
// /research/multigrade-fewest-terms-for-m-powers/ proves both, repeated terms
// included.
export function possibleShape(m: number, a: number, b: number) {
	return a >= m && b >= m + 1;
}

// The same with signs allowed (the section on terms with signs of that note):
// the even powers hold for the positive terms, so a solution has at least e
// against e + 1 terms for e even powers, and moving the negative terms across
// gives a positive solution for the o odd powers, so a + b >= 2o + 1.
export function possibleSignedShape(powers: number[], a: number, b: number) {
	const distinct = [...new Set(powers)];
	const odd = distinct.filter((power) => power % 2 === 1).length;
	const even = distinct.length - odd;
	return a >= even && b >= even + 1 && a + b >= 2 * odd + 1;
}

// The shapes the picked powers allow, for the grid of the Multigrade page: for
// each a, the first and last b. The refused shapes lie within these rows;
// shapeAllowed tells them apart. Shapes no solution for the picked powers can
// have are left out.
export function gridRows(
	edges: CategoryEdges,
	picked: number[],
	signed = false
): Map<number, [number, number]> {
	const possible = new Map<number, [number, number]>();
	const fits = (a: number, b: number) =>
		signed ? possibleSignedShape(picked, a, b) : possibleShape(new Set(picked).size, a, b);
	for (const [a, [from, to]] of allowedRows(edges, picked)) {
		let first = Math.max(from, a);
		while (first <= to && !fits(a, first)) first += 1;
		if (first <= to) possible.set(a, [first, to]);
	}
	return possible;
}

function allowedRows(edges: CategoryEdges, picked: number[]): Map<number, [number, number]> {
	const rows = new Map<number, [number, number]>();
	const top = Math.max(...picked);
	const small = SMALL_POWER_TERMS[top];
	if (small) {
		for (const [a, range] of Object.entries(small)) rows.set(Number(a), range);
		return rows;
	}
	if (!edges[top]) return rows;
	const curve = extraTerms(picked) > 0;
	for (let a = 1; a <= MAX_TERMS; a += 1) {
		const category = edges[top][a];
		let from = category?.[0] ?? Infinity;
		let to = category?.[1] ?? -Infinity;
		if (curve) {
			from = Math.min(from, a);
			to = Math.max(to, Math.min(termLimit(edges, picked, a) - a, MAX_TERMS));
		}
		if (to >= from) rows.set(a, [from, to]);
	}
	return rows;
}

// Whether the multigrade table takes a solution that holds for these powers
// with a against b terms: at least two powers besides k = 1, and an allowed
// shape.
export function tableAccepts(edges: CategoryEdges, powers: number[], a: number, b: number) {
	if (powers.filter((power) => power > 1).length < 2) return false;
	return shapeAllowed(edges, powers, a, b);
}
