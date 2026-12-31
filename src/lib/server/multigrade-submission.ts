import { parseAndVerify, type ParsedEquation } from './equations';
import { shapeOf } from './auto-category';
import { alsoExponents, alsoToken } from '$lib/multigrade';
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
	edges: CategoryEdges
): { match: MultigradeMatch } | { reason: string | null } {
	const shape = shapeOf(line);
	if (!shape || shape.exponents.size > 1) return { reason: null };
	// Written without powers, "93 + 80 + 60 = 95 + 66", the line is read for the
	// largest power it holds for; the lower ones are found from that below.
	const candidates = shape.exponents.size
		? [...shape.exponents]
		: Array.from({ length: 19 }, (_, index) => 20 - index);
	let exponent = 0;
	let verified: ParsedEquation | undefined;
	let failure: string | null = null;
	for (const candidate of candidates) {
		if (!Number.isInteger(candidate) || candidate < 2 || candidate > 20) return { reason: null };
		try {
			// Verified as an equality of its own numbers of terms: the same checks as
			// for a category (positive terms, no common factor, no term on both sides).
			verified = parseAndVerify(line, {
				id: 'multigrade',
				exponent: candidate,
				left_count: Math.min(shape.left, shape.right),
				right_count: Math.max(shape.left, shape.right),
				format: 'equality'
			});
			exponent = candidate;
			break;
		} catch (error) {
			failure = error instanceof Error ? error.message : null;
		}
	}
	// Without powers a line that holds for none is left to what the categories said.
	if (!verified) return { reason: shape.exponents.size ? failure : null };
	const also = alsoExponents(verified.left, verified.right, exponent);
	const powers = [...also.map((entry) => entry.exponent), exponent];
	if (powers.filter((power) => power > 1).length < 2) return { reason: null };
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
	const exponents = `,${[...also.map(alsoToken), exponent].join(',')},`;
	const largest = [...verified.left, ...verified.right].reduce((a, b) => (a > b ? a : b));
	const capped = cappedShape(exponents, verified.left.length, verified.right.length, largest);
	if (capped) return { reason: capped };
	return { match: { exponent, verified, powers, exponents } };
}
