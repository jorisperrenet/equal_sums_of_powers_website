// Multigrade identities: an equal sum of k-th powers whose terms also give
// equal sums for a lower exponent j, as in
//   3^6 + 19^6 + 22^6 = 10^6 + 15^6 + 23^6  and  3^2 + 19^2 + 22^2 = 10^2 + 15^2 + 23^2.
//
// For every identity of an equality category the lower exponents it also
// satisfies are kept in submissions.also_exponents as a list of tokens between
// commas, ",1s,2,": "2" when the j-th powers agree as displayed, and "1s" when
// they agree only after changing the signs of some terms. Signs may change
// only for an odd j under an even k, where they leave the k-th powers alone:
//   405^6 + 307^6 + 140^6 = 372^6 + 371^6 + 43^6  and  -405 + 140 + 307 = -372 + 43 + 371.
// All the signed exponents of one identity share one choice of signs: the
// signed terms are then an identity for those exponents together (and for the
// even ones, which do not see signs). Where the exponents that balance on their
// own need different signs, the largest set that one choice serves is kept;
// with at most MAX_SIGNED_TERMS terms no stored solution needs this.

// Signs are tried only for identities of at most this many terms. With more
// terms some choice of signs balances the first powers of almost any identity
// (545 of the 550 known (12, 8, 8) solutions), which says nothing about it, and
// the search would cost the Worker more than a request may use.
const MAX_SIGNED_TERMS = 10;

// A prime below 2^26: products of two residues stay below 2^53.
const SCREEN = 67108859;
const SCREEN_PRIME = BigInt(SCREEN);

export type AlsoExponent = { exponent: number; signed: boolean };

function powerSum(values: bigint[], exponent: number) {
	const power = BigInt(exponent);
	return values.reduce((total, value) => total + value ** power, 0n);
}

function absolute(value: bigint) {
	return value < 0n ? -value : value;
}

// Every subset sum of the values, with the subset that gives it as a bit mask.
// Sums are doubled in place: one pass per value, no copies of the map.
function subsetSums<T extends bigint | number>(values: T[], zero: T) {
	const sums = new Map<T, number>([[zero, 0]]);
	values.forEach((value, index) => {
		for (const [sum, mask] of [...sums]) {
			const next = ((sum as number) + (value as number)) as T;
			if (!sums.has(next)) sums.set(next, mask | (1 << index));
		}
	});
	return sums;
}

// A subset of the values whose sum is `half`, as a bit mask per half of the list.
function halfSubset<T extends bigint | number>(values: T[], half: T, zero: T) {
	const middle = Math.floor(values.length / 2);
	const first = subsetSums(values.slice(0, middle), zero);
	const second = subsetSums(values.slice(middle), zero);
	for (const [sum, mask] of first) {
		const other = second.get(((half as number) - (sum as number)) as T);
		if (other !== undefined) return { middle, mask, other };
	}
	return null;
}

// Signs (+1 or -1 per value) that make the signed sum zero, or null. A split
// into two halves keeps this at 2^(n/2) sums instead of 2^n.
function zeroSigns(values: bigint[]): number[] | null {
	const total = values.reduce((sum, value) => sum + value, 0n);
	if (total % 2n !== 0n || values.length > MAX_SIGNED_TERMS) return null;
	const half = total / 2n;
	// No value may outweigh all the others together. For the higher powers of
	// an identity the largest term nearly always does, which ends the search here.
	if (values.some((value) => value > half)) return null;
	// Plain numbers are exact up to 2^53 and several times faster than BigInt;
	// first powers and most cubes fit.
	const found =
		total <= BigInt(Number.MAX_SAFE_INTEGER)
			? halfSubset(values.map(Number), Number(half), 0)
			: halfSubset(values, half, 0n);
	if (!found) return null;
	const { middle, mask, other } = found;
	// The chosen subset is negated: its sum equals that of the rest.
	return values.map((_, index) =>
		(index < middle ? (mask >> index) & 1 : (other >> (index - middle)) & 1) ? -1 : 1
	);
}

// The signed terms of both sides for which the j-th powers agree, or null.
export function signedForm(left: bigint[], right: bigint[], exponent: number) {
	const power = BigInt(exponent);
	const terms = [...left, ...right].map(absolute);
	// Left terms count positively and right terms negatively towards zero.
	const signs = zeroSigns(terms.map((term) => term ** power));
	if (!signs) return null;
	// Flip everything so that the first term on the left stays positive.
	const flip = signs[0];
	const signed = terms.map((term, index) => {
		const side = index < left.length ? 1 : -1;
		return BigInt(signs[index] * side * flip) * term;
	});
	return { left: signed.slice(0, left.length), right: signed.slice(left.length) };
}

// One choice of signs (the first term kept positive) for which the sums of
// every one of the exponents agree, as the signed terms of both sides, or null.
// Only for identities of at most MAX_SIGNED_TERMS terms: 2^(n-1) choices.
export function sharedSigns(left: bigint[], right: bigint[], exponents: number[]) {
	const terms = [...left, ...right].map(absolute);
	if (terms.length > MAX_SIGNED_TERMS || !terms.length) return null;
	const sides = terms.map((_, index) => (index < left.length ? 1n : -1n));
	const powers = exponents.map((exponent) => terms.map((term) => term ** BigInt(exponent)));
	const odd = exponents.map((exponent) => exponent % 2 === 1);
	for (let mask = 0; mask < 1 << (terms.length - 1); mask += 1) {
		const sign = (index: number) => (index && (mask >> (index - 1)) & 1 ? -1n : 1n);
		const holds = powers.every(
			(list, which) =>
				list.reduce(
					(total, value, index) => total + sides[index] * (odd[which] ? sign(index) : 1n) * value,
					0n
				) === 0n
		);
		if (holds) {
			const signed = terms.map((term, index) => sign(index) * term);
			return { left: signed.slice(0, left.length), right: signed.slice(left.length) };
		}
	}
	return null;
}

// Of the exponents that each balance with some signs, the largest set that one
// choice of signs serves, in rising order. Nearly always all of them.
function sharedExponents(left: bigint[], right: bigint[], exponents: number[]) {
	if (exponents.length < 2 || sharedSigns(left, right, exponents)) return exponents;
	let best: number[] = exponents.slice(0, 1);
	for (let pick = 1; pick < 1 << exponents.length; pick += 1) {
		const subset = exponents.filter((_, index) => (pick >> index) & 1);
		if (subset.length > best.length && sharedSigns(left, right, subset)) best = subset;
	}
	return best;
}

// Signed terms written out for a note: "−405^1 + 140 …" without the exponent
// for first powers.
export function formatSignedSide(terms: bigint[], exponent: number) {
	return terms
		.map((term, index) => {
			const base = `${term < 0n ? -term : term}${exponent > 1 ? `^${exponent}` : ''}`;
			return index === 0 ? `${term < 0n ? '−' : ''}${base}` : `${term < 0n ? '−' : '+'} ${base}`;
		})
		.join(' ');
}

// The note on the powers that hold only with signs: the terms with the one
// choice of signs they share, or '' when none is found.
export function signedNote(left: bigint[], right: bigint[], exponents: number[]) {
	const form = sharedSigns(left, right, exponents);
	if (!form) return '';
	return `With these signs, for k = ${exponents.join(', ')}: ${formatSignedSide(form.left, 1)} = ${formatSignedSide(form.right, 1)}`;
}

// Whether some choice of signs can make the residues sum to zero modulo the
// screening prime: the same split into halves as zeroSigns, in plain numbers.
// A yes may be a coincidence (about one in a thousand); a no is certain.
function signsPossible(residues: number[]) {
	const total = residues.reduce((sum, value) => (sum + value) % SCREEN, 0);
	const middle = Math.floor(residues.length / 2);
	const sums = (values: number[]) => {
		let all = [0];
		for (const value of values) all = all.concat(all.map((sum) => (sum + value) % SCREEN));
		return all;
	};
	// A subset S is negated when 2 * sum(S) = total.
	const doubled = new Set(sums(residues.slice(0, middle)).map((sum) => (2 * sum) % SCREEN));
	return sums(residues.slice(middle)).some((sum) =>
		doubled.has((((total - 2 * sum) % SCREEN) + SCREEN) % SCREEN)
	);
}

// The signs a contributor gave, as the signed terms of both sides, in any order.
export type GivenSigns = { left: bigint[]; right: bigint[] };

// A line that gives the signs of its terms: a negative term is written in
// brackets, (-16)^6 or (−16)^k. Returns the line with every term made positive
// and the signed terms, or null when the line gives no signs. resolveSignedLine
// then decides which powers hold as written and which only with the signs.
export function splitSignedLine(line: string): { line: string; signs: GivenSigns } | null {
	const negative = /\(\s*[-−]\s*(\d+)\s*\)/g;
	if (!negative.test(line)) return null;
	const plain = line.replace(negative, '$1');
	const sides = line
		.replace(/^\s*\((?!\s*[-−])[^)]*\)/, '')
		.split('=')
		.map((side) =>
			side
				.replace(/\^\s*(\d+|k|\([^)]*\))|[⁰¹²³⁴⁵⁶⁷⁸⁹ᵏ]+/g, '')
				.split('+')
				.map((term) => term.trim())
		);
	if (sides.length !== 2) return null;
	const read = sides.map((side) =>
		side.map((term) => {
			const match = term.match(/^(?:\(\s*([-−])\s*(\d+)\s*\)|(\d+))$/);
			if (!match) return null;
			return match[3] !== undefined ? BigInt(match[3]) : -BigInt(match[2]);
		})
	);
	if (read.some((side) => side.some((term) => term === null))) return null;
	const [left, right] = read as bigint[][];
	return { line: plain, signs: { left, right } };
}

// What a line with signs stands for. The powers that hold for the terms made
// positive are the plain ones, and the largest of them is the power the line is
// stored under; the odd powers that hold with exactly the given signs, below or
// above it, are the signed ones (alsoExponents). Written as
//   7^5 + 7^5 + 14^5 + 14^5 = (-1)^5 + 2^5 + 4^5 + 10^5 + 12^5 + 15^5
// the line is stored under k = 4 as ((k=2,4; ±1,3,5), 4, 6). When no power of
// 2 or more holds for the positive terms, the negative terms are moved to the
// other side instead, and the line is an ordinary one. A string says what is
// wrong.
export function resolveSignedLine(
	signs: GivenSigns,
	written: number
): { line: string; signs: GivenSigns | null; exponent: number } | string {
	const holds = (left: bigint[], right: bigint[], power: number) =>
		powerSum(left, power) === powerSum(right, power);
	if (!holds(signs.left, signs.right, written))
		return `The line does not hold for k = ${written} with these signs.`;
	const left = signs.left.map(absolute);
	const right = signs.right.map(absolute);
	const plain: number[] = [];
	for (let power = 2; power <= 20; power += 1) if (holds(left, right, power)) plain.push(power);
	const side = (terms: bigint[], power: number) =>
		terms.map((term) => `${term}^${power}`).join(' + ');
	if (!plain.length) {
		// Only odd powers hold: the negative terms go to the other side.
		const movedLeft = [
			...signs.left.filter((t) => t > 0n),
			...signs.right.filter((t) => t < 0n).map(absolute)
		];
		const movedRight = [
			...signs.right.filter((t) => t > 0n),
			...signs.left.filter((t) => t < 0n).map(absolute)
		];
		return {
			line: `${side(movedLeft, written)} = ${side(movedRight, written)}`,
			signs: null,
			exponent: written
		};
	}
	// The line's power is the largest that holds for the positive terms.
	const exponent = Math.max(...plain);
	return { line: `${side(left, exponent)} = ${side(right, exponent)}`, signs, exponent };
}

// The given signs laid on the sides as verified (which may have swapped them):
// null when the absolute values do not match.
function placeSigns(a: bigint[], b: bigint[], signs: GivenSigns): GivenSigns | null {
	const key = (terms: bigint[]) =>
		terms
			.map(absolute)
			.sort((x, y) => (x < y ? -1 : x > y ? 1 : 0))
			.join(',');
	if (key(a) === key(signs.left) && key(b) === key(signs.right)) return signs;
	if (key(a) === key(signs.right) && key(b) === key(signs.left))
		return { left: signs.right, right: signs.left };
	return null;
}

// The lower exponents an identity of k-th powers also satisfies. With signs
// given (splitSignedLine), an odd exponent that does not hold as written is
// tested with those signs only, however many terms there are, and the odd
// exponents above k up to 20 are tested with them as well: the signed powers of
// a line need not lie below its largest plain one.
export function alsoExponents(
	left: bigint[],
	right: bigint[],
	exponent: number,
	given: GivenSigns | null = null
): AlsoExponent[] {
	const placed = given ? placeSigns(left, right, given) : null;
	const found: AlsoExponent[] = [];
	const a = left.map(absolute);
	const b = right.map(absolute);
	// Cheap screens in plain numbers decide nearly every exponent; the exact
	// BigInt check runs only for the few that pass. Residues modulo a prime
	// below 2^26 keep every product exact, and floating-point powers are good
	// enough to see that one term outweighs all the others.
	const residuesA = a.map((term) => Number(term % SCREEN_PRIME));
	const residuesB = b.map((term) => Number(term % SCREEN_PRIME));
	const powersA = residuesA.map(() => 1);
	const powersB = residuesB.map(() => 1);
	const approximate = [...a, ...b].map(Number);
	const sum = (values: number[]) => values.reduce((total, value) => (total + value) % SCREEN, 0);
	for (let j = 1; j < exponent; j += 1) {
		residuesA.forEach((residue, index) => (powersA[index] = (powersA[index] * residue) % SCREEN));
		residuesB.forEach((residue, index) => (powersB[index] = (powersB[index] * residue) % SCREEN));
		if (sum(powersA) === sum(powersB) && powerSum(a, j) === powerSum(b, j)) {
			found.push({ exponent: j, signed: false });
			continue;
		}
		if (placed) {
			if (j % 2 === 1 && powerSum(placed.left, j) === powerSum(placed.right, j))
				found.push({ exponent: j, signed: true });
			continue;
		}
		if (j % 2 === 0 || exponent % 2 === 1) continue;
		if (approximate.length > MAX_SIGNED_TERMS) continue;
		const powers = approximate.map((term) => term ** j);
		const total = powers.reduce((left, right) => left + right, 0);
		if (Math.max(...powers) > total * 0.500001) continue;
		if (!signsPossible([...powersA, ...powersB])) continue;
		if (signedForm(a, b, j)) found.push({ exponent: j, signed: true });
	}
	if (placed) {
		for (let j = exponent + 1; j <= 20; j += 1) {
			if (j % 2 === 1 && powerSum(placed.left, j) === powerSum(placed.right, j))
				found.push({ exponent: j, signed: true });
		}
		return found;
	}
	const signed = found.filter((entry) => entry.signed).map((entry) => entry.exponent);
	const kept = sharedExponents(a, b, signed);
	const result = found.filter((entry) => !entry.signed || kept.includes(entry.exponent));
	// The choice of signs found below k serves the odd powers above it as well,
	// up to 20: one sum each, no search.
	const choice = kept.length ? sharedSigns(a, b, kept) : null;
	if (choice) {
		for (let j = exponent + 1; j <= 20; j += 2 - (j % 2)) {
			if (j % 2 === 1 && powerSum(choice.left, j) === powerSum(choice.right, j))
				result.push({ exponent: j, signed: true });
		}
	}
	return result;
}

// A line of positive terms written in one power, moved to the largest power up
// to 20 it holds for: 23^4 + … = 22^4 + … becomes 23^6 + … = 22^6 + … when the
// sixth powers agree as well. Returns null when there is nothing to move: the
// line is not of that form, or no higher power holds.
export function liftLine(line: string): { line: string; from: number; to: number } | null {
	const sides = line.split('=');
	if (sides.length !== 2) return null;
	const read = sides.map((side) =>
		side.split('+').map((term) => term.trim().match(/^(\d+)\s*\^\s*(\d+)$/))
	);
	if (read.some((side) => !side.length || side.some((match) => !match))) return null;
	const matches = read.flat() as RegExpMatchArray[];
	const from = Number(matches[0][2]);
	if (matches.some((match) => Number(match[2]) !== from)) return null;
	const [left, right] = read.map((side) => side.map((match) => BigInt(match![1])));
	let to = from;
	for (let power = from + 1; power <= 20; power += 1)
		if (powerSum(left, power) === powerSum(right, power)) to = power;
	if (to === from) return null;
	const write = (terms: bigint[]) => terms.map((term) => `${term}^${to}`).join(' + ');
	return { line: `${write(left)} = ${write(right)}`, from, to };
}

export function alsoToken({ exponent, signed }: AlsoExponent) {
	return `${exponent}${signed ? 's' : ''}`;
}

// The stored form, ",1s,2,", or null when there is no lower exponent.
export function serializeAlso(found: AlsoExponent[]) {
	return found.length ? `,${found.map(alsoToken).join(',')},` : null;
}

export function parseAlso(stored: string | null | undefined): AlsoExponent[] {
	return (stored ?? '')
		.split(',')
		.filter(Boolean)
		.map((token) => ({ exponent: Number.parseInt(token, 10), signed: token.endsWith('s') }));
}

// A filter token as written in ?also=, such as "2" or "1s".
export function isAlsoToken(token: string) {
	return /^([1-9]|1\d)s?$/.test(token);
}

// "k = 2", or "k = ±1" for an exponent that holds only with signs.
export function formatAlso({ exponent, signed }: AlsoExponent) {
	return `k = ${signed ? '±' : ''}${exponent}`;
}
