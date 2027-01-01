import { parseAndVerify, type ParsedEquation } from './equations';
import { shapeOf } from './auto-category';
import { alsoExponents, alsoToken, type GivenSigns } from '$lib/multigrade';
import {
	cappedShape,
	tableAccepts,
	tooPlentiful,
	type CategoryEdges
} from '$lib/multigrade-limits';

// A contributed equation that fits no category may still belong on the
// Multigrade page: when it also holds for lower powers and its numbers of terms
// are within the limits for those powers (src/lib/multigrade-limits.ts), it is
// stored in the multigrades table (migration 0080).

export type MultigradeMatch = {
	exponent: number;
	verified: ParsedEquation;
	// Every power the identity holds for, the largest last.
	powers: number[];
	// The same in stored form, ",1s,2,6,".
	exponents: string;
};

// The match, or the reason there is none. A null reason means the equation is
// no multigrade at all, so that what the categories said about it stands.
export function matchMultigrade(
	line: string,
	edges: CategoryEdges,
	signs: GivenSigns | null = null
): { match: MultigradeMatch } | { reason: string | null } {
	const shape = shapeOf(line);
	if (!shape || shape.exponents.size > 1) return { reason: null };
	// Written without powers, the line is read for the largest power it holds
	// for; the lower ones are found from that below.
	const exponent = shape.exponents.size
		? [...shape.exponents][0]
		: Math.max(...(shape.holds ?? []));
	if (!Number.isInteger(exponent) || exponent < 2 || exponent > 20) return { reason: null };
	let verified: ParsedEquation;
	try {
		// Verified as an equality of its own numbers of terms: the same checks as
		// for a category (positive terms, no common factor, no term on both sides).
		verified = parseAndVerify(line, {
			id: 'multigrade',
			exponent,
			left_count: Math.min(shape.left, shape.right),
			right_count: Math.max(shape.left, shape.right),
			format: 'equality'
		});
	} catch (error) {
		return { reason: error instanceof Error ? error.message : null };
	}
	const also = alsoExponents(verified.left, verified.right, exponent, signs);
	const powers = [...also.map((entry) => entry.exponent), exponent].sort((a, b) => a - b);
	if (powers.filter((power) => power > 1).length < 2) return { reason: null };
	// The limits are those of a solution for all these powers without signs:
	// a signed solution takes exactly the numbers of terms a plain one does.
	if (tooPlentiful(powers, verified.left.length, verified.right.length)) {
		return {
			reason: `No category on the site has these numbers of terms, and multigrades for k = ${powers.join(', ')} with ${verified.left.length} against ${verified.right.length} terms are too plentiful for the Multigrade page to list.`
		};
	}
	if (!tableAccepts(edges, powers, verified.left.length, verified.right.length)) {
		return {
			reason: `No category on the site has these numbers of terms, and as a multigrade for k = ${powers.join(', ')} it has more terms than the Multigrade page takes.`
		};
	}
	const exponents = `,${[...also, { exponent, signed: false }]
		.sort((a, b) => a.exponent - b.exponent)
		.map(alsoToken)
		.join(',')},`;
	const largest = [...verified.left, ...verified.right].reduce((a, b) => (a > b ? a : b));
	const capped = cappedShape(exponents, verified.left.length, verified.right.length, largest);
	if (capped) return { reason: capped };
	return { match: { exponent, verified, powers, exponents } };
}
