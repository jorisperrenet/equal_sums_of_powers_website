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
// Each exponent is tested on its own; two signed exponents of one identity
// need not share a choice of signs.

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

// The note on a power that holds only with signs: the identity with the signs
// for which the j-th powers agree, or '' when none are found.
export function signedNote(left: bigint[], right: bigint[], exponent: number) {
	const form = signedForm(left, right, exponent);
	if (!form) return '';
	return `With these signs: ${formatSignedSide(form.left, exponent)} = ${formatSignedSide(form.right, exponent)}`;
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

// The lower exponents an identity of k-th powers also satisfies.
export function alsoExponents(left: bigint[], right: bigint[], exponent: number): AlsoExponent[] {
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
		if (j % 2 === 0 || exponent % 2 === 1 || approximate.length > MAX_SIGNED_TERMS) continue;
		const powers = approximate.map((term) => term ** j);
		const total = powers.reduce((left, right) => left + right, 0);
		if (Math.max(...powers) > total * 0.500001) continue;
		if (!signsPossible([...powersA, ...powersB])) continue;
		if (signedForm(a, b, j)) found.push({ exponent: j, signed: true });
	}
	return found;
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

// "k = 2" or "k = 1 (±)".
export function formatAlso({ exponent, signed }: AlsoExponent) {
	return `k = ${exponent}${signed ? ' (±)' : ''}`;
}
