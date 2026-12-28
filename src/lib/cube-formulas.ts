// Sums of three cubes equal to a cube or to twice a cube are produced without
// end by formulas (the two below, Lehmer's polynomials, Pell-type recurrences),
// so the form takes them only with terms of at most FORMULA_TARGET_MAX_DIGITS
// digits, the range the archive holds in full. No such formula is known for
// any other N. knownCubeFormula names the formula behind a solution.
//
//   Mahler (1936):      (9t⁴)³ + (3t − 9t⁴)³ + (1 − 9t³)³ = 1
//   Werebrusov (1908):  (1 + 6t³)³ + (1 − 6t³)³ + (−6t²)³ = 2
//
// Both are taken times a, for N = a³ and N = 2a³, and with t any nonzero
// rational that leaves the three terms whole: t = 1/2 at a = 4 gives
// 7³ + 1³ + (−6)³ = 128. At t = 0 they give a³ = a³ and a³ + a³ = 2a³.

export const FORMULA_TARGET_MAX_DIGITS = 7;

const ORDERS = [
	[0, 1, 2],
	[0, 2, 1],
	[1, 0, 2],
	[1, 2, 0],
	[2, 0, 1],
	[2, 1, 0]
] as const;

// The integer a with a³ = n, or null.
function cubeRoot(n: bigint) {
	if (n <= 0n) return null;
	let root = BigInt(Math.round(Math.cbrt(Number(n))));
	while (root ** 3n > n) root -= 1n;
	while ((root + 1n) ** 3n <= n) root += 1n;
	return root ** 3n === n ? root : null;
}

// For N = a³ or N = 2a³, which of the two it is and a; null for any other N.
export function formulaTarget(n: bigint) {
	const cube = cubeRoot(n);
	if (cube !== null) return { kind: 'cube' as const, a: cube };
	const half = n % 2n === 0n ? cubeRoot(n / 2n) : null;
	return half === null ? null : { kind: 'twice' as const, a: half };
}

// (x, y, z) = a · (9t⁴, 3t − 9t⁴, 1 − 9t³) with t = p/q, where 9t⁴ / 9t³ gives
// t = x / (a − z).
function fromMahler([x, y, z]: bigint[], a: bigint) {
	const p = x;
	const q = a - z;
	if (p === 0n || q === 0n) return false;
	return (
		x * q ** 4n === 9n * a * p ** 4n &&
		y * q ** 4n === a * (3n * p * q ** 3n - 9n * p ** 4n) &&
		z * q ** 3n === a * (q ** 3n - 9n * p ** 3n)
	);
}

// (x, y, z) = a · (1 + 6t³, 1 − 6t³, −6t²) with t = p/q, where 12t³ / −6t²
// gives t = (y − x) / 2z.
function fromWerebrusov([x, y, z]: bigint[], a: bigint) {
	const p = y - x;
	const q = 2n * z;
	if (p === 0n || q === 0n) return false;
	return (
		x * q ** 3n === a * (q ** 3n + 6n * p ** 3n) &&
		y * q ** 3n === a * (q ** 3n - 6n * p ** 3n) &&
		z * q ** 2n === -6n * a * p ** 2n
	);
}

// The formula that produces these three terms for the target n, or null.
export function knownCubeFormula(terms: bigint[], n: bigint) {
	const target = formulaTarget(n);
	if (!target || terms.length !== 3) return null;
	const produces = target.kind === 'cube' ? fromMahler : fromWerebrusov;
	const found = ORDERS.some((order) =>
		produces(
			order.map((index) => terms[index]),
			target.a
		)
	);
	if (!found) return null;
	return target.kind === 'cube' ? 'Mahler (1936)' : 'Werebrusov (1908)';
}
