import {
	parseAndVerify,
	plusSeparated,
	type CategoryShape,
	type ParsedEquation
} from './equations';

// Finds every category an equation belongs to, for a submission that does not
// name one. The equation is offered to each category as written, and then in
// the other forms the same identity takes on the site:
//   * an equal sum a^k + ... = b^k + ... with as many terms as an integer-target
//     category (k, m; N) holds is also its row for N = 0, and back;
//   * a near miss a^k + ... = b^k + ... ± 1 is also a row for N = 1, and back.
// Each candidate still passes through parseAndVerify, so nothing is added to a
// category whose rules (term counts, primitivity, conditions) it does not meet.

export type CategoryMatch = { category: CategoryShape; verified: ParsedEquation };

const SHAPE_ERROR =
	/needs|category prefix|Put one integer|Write the right side|exponent must be|not a non-negative integer|not a valid signed|Use exactly one|N must be between/;

function signedSum(positive: bigint[], negative: bigint[]) {
	return `${positive.join(' + ')}${negative.map((term) => ` - ${term}`).join('')}`;
}

// The other ways to write a verified identity of this category.
function otherForms({ category, verified }: CategoryMatch): string[] {
	const { left, right } = verified;
	if (category.format === 'target') {
		const positive = left.filter((term) => term > 0n);
		const negative = left.filter((term) => term < 0n).map((term) => -term);
		if (left.some((term) => term === 0n) || !positive.length || !negative.length) return [];
		const target = right[0];
		if (target === 0n) return [`${positive.join(' + ')} = ${negative.join(' + ')}`];
		if (target === 1n) {
			return [
				`${positive.join(' + ')} = ${negative.join(' + ')} + 1`,
				`${negative.join(' + ')} = ${positive.join(' + ')} - 1`
			];
		}
		return [];
	}
	if (category.format === 'near_miss') {
		const bases = right.slice(0, -1);
		// left = bases + 1, or bases = left + 1 when the residual is -1.
		return right[right.length - 1] === 1n
			? [`${signedSum(left, bases)} = 1`]
			: [`${signedSum(bases, left)} = 1`];
	}
	return [`${signedSum(left, right)} = 0`];
}

// The numbers of terms on each side and the exponents written in an equation,
// read without verifying anything. It rules out nearly every category before
// the exact check, which would otherwise run (and fail) once per category.
export function shapeOf(text: string) {
	const sides = plusSeparated(text.replace(/^\s*\([^)]*\)/, '').replaceAll('−', '-')).split('=');
	if (sides.length !== 2) return null;
	const counts = sides.map((side) => side.replace(/^[+-]/, '').split(/[+-]+/).length);
	const exponents = new Set(
		[...text.matchAll(/\^\s*(\d+)|([⁰¹²³⁴⁵⁶⁷⁸⁹]+)/g)].map((match) =>
			match[1]
				? Number(match[1])
				: Number([...match[2]].map((digit) => '⁰¹²³⁴⁵⁶⁷⁸⁹'.indexOf(digit)).join(''))
		)
	);
	return { left: counts[0], right: counts[1], exponents, holds: powersHeld(sides, exponents.size) };
}

// For an equal sum written without powers, "27 + 84 + 110 + 133 = 144": every
// power from 2 to 20 it holds for, found in one pass. Null when powers are
// written or the line is not such a sum (a signed target, a near miss, a typo),
// and then the categories decide as before.
function powersHeld(sides: string[], written: number) {
	if (written) return null;
	const terms = sides.map((side) => side.split('+'));
	if (terms.flat().some((term) => !/^\d{1,100}$/.test(term))) return null;
	const [left, right] = terms.map((side) => side.map(BigInt));
	const sum = (side: bigint[], power: bigint) =>
		side.reduce((total, term) => total + term ** power, 0n);
	const held: number[] = [];
	for (let power = 2; power <= 20; power += 1) {
		if (sum(left, BigInt(power)) === sum(right, BigInt(power))) held.push(power);
	}
	return held;
}

function fits(category: CategoryShape, shape: NonNullable<ReturnType<typeof shapeOf>>) {
	if (shape.exponents.size && !shape.exponents.has(category.exponent)) return false;
	// A bare equal sum is offered only to the powers it holds for.
	if (shape.holds && (category.format ?? 'equality') === 'equality') {
		if (!shape.holds.includes(category.exponent)) return false;
	}
	const { left, right } = shape;
	const { left_count: m, right_count: n } = category;
	if (category.format === 'target') {
		return (left === 1 && right === m) || (right === 1 && left === m);
	}
	// The ±1 of a near miss is one more term on the right.
	if (category.format === 'near_miss') return left === m && right === n + 1;
	return (left === m && right === n) || (left === n && right === m);
}

export function matchCategories(
	line: string,
	categories: CategoryShape[]
): { matches: CategoryMatch[]; reason: string } {
	const matches = new Map<string, CategoryMatch>();
	const errors: string[] = [];
	const offer = (text: string, candidates: CategoryShape[], collect: boolean) => {
		const shape = shapeOf(text);
		if (!shape) {
			if (collect) errors.push('Use exactly one equals sign.');
			return;
		}
		for (const category of candidates) {
			if (matches.has(category.id) || !fits(category, shape)) continue;
			try {
				matches.set(category.id, { category, verified: parseAndVerify(text, category) });
			} catch (error) {
				if (collect && error instanceof Error) errors.push(error.message);
			}
		}
	};
	offer(line, categories, true);
	// One round is enough: every form of an identity is reachable from any other
	// through the integer-target form.
	for (let round = 0; round < 2; round += 1) {
		for (const match of [...matches.values()]) {
			const sameExponent = categories.filter(
				(category) => category.exponent === match.category.exponent
			);
			for (const form of otherForms(match)) offer(form, sameExponent, false);
		}
	}
	if (matches.size) return { matches: [...matches.values()], reason: '' };
	// Prefer a reason about the equation itself over one about a category's shape.
	const specific =
		errors.find((message) => !SHAPE_ERROR.test(message)) ??
		(shapeOf(line)?.holds?.length === 0 ? 'Not equal for any power from 2 to 20.' : undefined);
	return {
		matches: [],
		reason:
			specific ??
			errors.find((message) => /not a |Use exactly one|N must be between/.test(message)) ??
			'No category on the site has this exponent and these numbers of terms.'
	};
}
