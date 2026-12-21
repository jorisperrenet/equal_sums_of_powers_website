export const TARGET_MIN = 0;
export const TARGET_MAX = 2500;
export const TARGET_COUNT = TARGET_MAX - TARGET_MIN + 1;

// Whether N can be a sum of `count` signed k-th powers at all. Cubes are 0 or
// ±1 modulo 9, so three of them never give 4 or 5 modulo 9; and N = 0 has only
// the cancelling representations x³ + (−x)³ + 0³, which the archive excludes.
export function targetPossible(exponent: number, count: number, n: number) {
	if (exponent === 3 && count === 3) return n !== 0 && n % 9 !== 4 && n % 9 !== 5;
	return true;
}
