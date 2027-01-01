// Parameterizations: infinite families of solutions (migration 0089). A family
// is a research page with a grade and the shapes it lands in. What the server
// and the pages share: how a listed family looks, the text of a new one as
// Markdown, and reading and checking the shapes an editor or a visitor types.

export type Grade = 'family' | 'elliptic';

export const GRADE_LABEL: Record<Grade, string> = {
	family: 'parametric family',
	elliptic: 'elliptic curve'
};

export const GRADE_ABOUT: Record<Grade, string> = {
	family: 'An identity in free parameters, or one that holds on a conic or a Pell equation.',
	elliptic: 'An identity that holds on an elliptic curve with infinitely many rational points.'
};

// The powers of a shape in rising order. Those in `signed` hold only after some
// terms are given a minus sign, one choice of signs for all of them, and are
// written after the others under one ± (signed-powers.ts): ((k=2,4,6; ±1), 4, 4)
// is another shape than ((k=1,2,4,6), 4, 4).
export type FamilyShape = { powers: number[]; signed?: number[]; left: number; right: number };

// A shape with the solution that shows it and what is said about it.
// `finite` marks a shape the family reaches only at finitely many values of its
// parameters, where a term vanishes or cancels against one on the other side:
// the family gives a few solutions of that shape, not infinitely many. Such a
// shape is shown on the page of the family and nowhere else: it marks no cell
// of a grid and puts the family in no list (migration 0009).
export type ShapeEntry = FamilyShape & {
	exampleLeft: string[];
	exampleRight: string[];
	note: string;
	finite?: boolean;
};

export type Family = {
	// Of the research page that holds the family.
	id: number;
	slug: string;
	title: string;
	titleHtml: string;
	grade: Grade;
	state: 'draft' | 'pending' | 'published';
	shapes: FamilyShape[];
	// The typeset text of the page; null when it was not read for this page.
	html: string | null;
	// How the family gives the shape the page is about, typeset: the identity
	// with its terms on the sides of that shape where it is written for another,
	// and one solution of that shape. Absent on pages that are about no one shape.
	hereHtml?: string;
};

// The text of a new family as Markdown, as the form for visitors builds it.
export function familyMarkdown(family: {
	conditions: string;
	identity: string;
	note: string;
	credit: string;
	year: string;
}): string {
	const parts: string[] = [];
	if (family.conditions.trim()) parts.push(`**Conditions.** $${family.conditions.trim()}$`);
	parts.push(`$$${family.identity.trim()}$$`);
	if (family.note.trim()) parts.push(family.note.trim());
	const credit = [family.credit.trim(), family.year.trim()].filter(Boolean).join(', ');
	if (credit) parts.push(`**Credit.** ${credit}.`);
	return parts.join('\n\n');
}

import { sharedSigns } from './multigrade';
import { writePowers, type PowerStyle } from './signed-powers';

// ',1s,2,4,6,' as stored, [1, 2, 4, 6] as used. A signed power is stored with
// an s after it, as in multigrades.exponents, so that a search for ',1,' finds
// only the shapes whose first powers agree as written.
export function parsePowers(stored: string): number[] {
	return stored
		.split(',')
		.filter(Boolean)
		.map((power) => Number.parseInt(power, 10));
}

// The powers of a stored list that hold only with signs: [1] for ',1s,2,4,6,'.
export function parseSigned(stored: string): number[] {
	return stored
		.split(',')
		.filter((power) => power.endsWith('s'))
		.map((power) => Number.parseInt(power, 10));
}

export function storePowers(powers: number[], signed: number[] = []): string {
	return `,${powers.map((power) => (signed.includes(power) ? `${power}s` : power)).join(',')},`;
}

// The powers of a shape as they are written: "2,4,6; ±1,3".
export function powersWritten(
	shape: { powers: number[]; signed?: number[] },
	style: PowerStyle = 'compact'
): string {
	const signed = shape.signed ?? [];
	return writePowers(
		shape.powers.filter((power) => !signed.includes(power)),
		signed,
		style
	);
}

export function shapeLabel(shape: FamilyShape): string {
	// One power: (5, 1, 5). Several: ((k=1,2,4), 3, 3), the powers in the place
	// of the one power, and ((k=2,4,6; ±1,3), 5, 5) with signed ones.
	return shape.powers.length === 1
		? `(${shape.powers[0]}, ${shape.left}, ${shape.right})`
		: `((k=${powersWritten(shape)}), ${shape.left}, ${shape.right})`;
}

// The list of powers someone typed: "2, 4, 6", or "2, 4, 6; ±1, 3" (± also
// written +-) when the odd powers agree only after some terms get a minus sign.
// Every power after the ± is signed; "1s" marks one as well.
export function readPowers(text: string): { powers: number[]; signed: number[] } | string {
	const normal = text.replace(/\+\s*\/?\s*-\s*/g, '±');
	const at = normal.indexOf('±');
	const list = (part: string, signed: boolean) =>
		part
			.replaceAll('±', ' ')
			.split(/[\s,;]+/)
			.filter(Boolean)
			.map((token) => {
				const match = token.match(/^(\d{1,2})(s?)$/);
				return {
					power: match ? Number(match[1]) : NaN,
					signed: signed || Boolean(match?.[2])
				};
			});
	const read =
		at < 0
			? list(normal, false)
			: [...list(normal.slice(0, at), false), ...list(normal.slice(at), true)];
	if (!read.length) return 'Give the powers the identity holds for, such as 2, 4, 6.';
	if (read.some(({ power }) => !(power >= 1 && power <= 20)))
		return 'The powers must be whole numbers from 1 to 20; those that hold only with signs come last, after ±, as in 2, 4, 6; ±1, 3.';
	const powers = [...new Set(read.map(({ power }) => power))].sort((a, b) => a - b);
	const largest = powers[powers.length - 1];
	if (largest < 2) return 'The largest power must be at least 2.';
	const signed = powers.filter((power) => read.some((one) => one.power === power && one.signed));
	// Signs leave the other powers alone only when those are even.
	if (signed.some((power) => power % 2 === 0))
		return 'Only an odd power can hold with signs: an even power does not see them. Write the signed powers last, after ±, as in 2, 4, 6; ±1, 3.';
	if (signed.length && powers.some((power) => power % 2 === 1 && !signed.includes(power)))
		return 'A signed power needs every other power to be even: signs change the sums of odd powers.';
	return { powers, signed };
}

// One side of an example: positive whole numbers separated by commas or spaces.
export function readTerms(text: string): bigint[] | string {
	const parts = text.split(/[\s,;+]+/).filter(Boolean);
	if (!parts.length || parts.length > 60) return 'Each side of the example has 1 to 60 terms.';
	if (parts.some((part) => !/^[1-9]\d{0,199}$/.test(part)))
		return 'The terms of the example must be positive whole numbers.';
	return parts.map((part) => BigInt(part));
}

// Null when the example holds for every power, otherwise what is wrong.
// A signed power must hold with signs and not as written, and one choice of
// signs must serve all the signed powers together.
export function checkExample(
	powers: number[],
	left: bigint[],
	right: bigint[],
	signed: number[] = []
): string | null {
	const repeated = left.find((term) => right.includes(term));
	if (repeated !== undefined) return `The term ${repeated} is on both sides of the example.`;
	for (const power of powers) {
		const sum = (terms: bigint[]) =>
			terms.reduce((total, term) => total + term ** BigInt(power), 0n);
		const holds = sum(left) === sum(right);
		if (!signed.includes(power)) {
			if (!holds) return `The example does not hold for the power ${power}.`;
		} else if (holds) {
			return `The example holds for the power ${power} as written: give it without ±.`;
		} else if (left.length + right.length > 10) {
			return `A signed power is checked for at most 10 terms in all; leave ±${power} out.`;
		}
	}
	if (signed.length && !sharedSigns(left, right, signed))
		return signed.length === 1
			? `No choice of signs makes the example hold for the power ${signed[0]}.`
			: `No one choice of signs makes the example hold for the powers ${signed.join(', ')} together.`;
	return null;
}

// One shape from what was typed for it: the powers and the two sides of a
// solution. The shorter side becomes the left one, as in the names of the
// categories. A string says what is wrong.
export function readShape(
	powersText: string,
	leftText: string,
	rightText: string,
	note = '',
	finite = false
): ShapeEntry | string {
	const read = readPowers(powersText);
	if (typeof read === 'string') return read;
	const { powers, signed } = read;
	const sides = [readTerms(leftText), readTerms(rightText)];
	const unread = sides.find((side) => typeof side === 'string');
	if (typeof unread === 'string') return unread;
	const [left, right] = (sides as bigint[][]).sort((a, b) => a.length - b.length);
	const wrong = checkExample(powers, left, right, signed);
	if (wrong) return wrong;
	if (note.length > 4000) return 'The text of a shape is limited to 4,000 characters.';
	return {
		powers,
		...(signed.length ? { signed } : {}),
		left: left.length,
		right: right.length,
		exampleLeft: left.map(String),
		exampleRight: right.map(String),
		note,
		...(finite ? { finite } : {})
	};
}

// The shapes of a family as an editor types them: blocks separated by an empty
// line. The first line of a block is "powers | terms of one side | terms of the
// other"; the lines after it, if any, are the text for that shape.
//
//   5 | 12, 38 | 5, 13, 25, 37
//   For $0<(u/v)^5<25$ the term $u^5-25v^5$ is negative ...
//
// A fourth field "finite" on the first line marks a shape that the family
// reaches at finitely many parameter values only:
//
//   1, 2, 4, 6, 8 | 3, 4, 19, 27, 34, 35 | 1, 7, 17, 30, 31, 36 | finite
export function shapesAsText(shapes: ShapeEntry[]): string {
	return shapes
		.map((shape) =>
			[
				`${powersWritten(shape, 'text')} | ${shape.exampleLeft.join(', ')} | ${shape.exampleRight.join(', ')}${shape.finite ? ' | finite' : ''}`,
				// An empty line inside the text would end the block.
				...(shape.note.trim() ? [shape.note.trim().replace(/\n\s*\n/g, '\n')] : [])
			].join('\n')
		)
		.join('\n\n');
}

export function readShapes(text: string): ShapeEntry[] | string {
	const blocks = text
		.replace(/\r\n/g, '\n')
		.split(/\n\s*\n/)
		.map((block) => block.trim())
		.filter(Boolean);
	if (!blocks.length) return 'Give at least one shape with a solution.';
	if (blocks.length > 40) return 'A family has at most 40 shapes.';
	const shapes: ShapeEntry[] = [];
	for (const [index, block] of blocks.entries()) {
		const [first, ...rest] = block.split('\n');
		const fields = first.split('|');
		const finite = fields.length === 4 && fields[3].trim().toLowerCase() === 'finite';
		if (fields.length !== 3 && !finite)
			return `Shape ${index + 1}: the first line is “powers | terms of one side | terms of the other”, with “| finite” after it for a shape reached at finitely many parameter values only.`;
		const shape = readShape(fields[0], fields[1], fields[2], rest.join('\n').trim(), finite);
		if (typeof shape === 'string') return `Shape ${index + 1}: ${shape}`;
		if (
			shapes.some(
				(other) =>
					other.left === shape.left &&
					other.right === shape.right &&
					powersWritten(other) === powersWritten(shape)
			)
		)
			return `Shape ${index + 1} is listed twice.`;
		shapes.push(shape);
	}
	return shapes;
}

// The same label as TeX, for titles: $(5,1,5)$ and $((k=1,2,4),\,3,\,3)$.
export function shapeTex(shape: FamilyShape): string {
	return shape.powers.length === 1
		? `(${shape.powers[0]},\\,${shape.left},\\,${shape.right})`
		: `((k=${powersWritten(shape, 'tex')}),\\,${shape.left},\\,${shape.right})`;
}

// And as HTML set like a formula (.shape-math in layout.css): lists of shapes
// are long, and typesetting each with KaTeX would cost more than it is worth.
export function shapeHtml(shape: FamilyShape): string {
	const body =
		shape.powers.length === 1
			? `${shape.powers[0]}, ${shape.left}, ${shape.right}`
			: `(<i>k</i> = ${powersWritten(shape, 'text')}), ${shape.left}, ${shape.right}`;
	return `<span class="shape-math">(${body})</span>`;
}

const escapeHtml = (text: string) =>
	text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

// The title of a family as HTML without typesetting: the shape in it, written
// as a formula by shapeTex, becomes the light form of shapeHtml. Null when the
// title holds any other formula, which then needs the real typesetter. A list
// of four hundred typeset titles would weigh more than a megabyte.
export function lightTitleHtml(title: string): string | null {
	const pieces = title.split('$');
	if (pieces.length % 2 === 0) return null;
	let html = '';
	for (const [index, piece] of pieces.entries()) {
		if (index % 2 === 0) {
			html += escapeHtml(piece);
			continue;
		}
		const several = piece.match(
			/^\(\(k=([-0-9,]+(?:;\\,\\pm [-0-9,]+)?|\\pm [-0-9,]+|[-0-9,]*\\dots[-0-9,]*)\),\\,(\d+),\\,(\d+)\)$/
		);
		const one = piece.match(/^\((\d+),\\,(\d+),\\,(\d+)\)$/);
		if (several) {
			const powers = several[1]
				.replace('\\dots', '…')
				.replace(';\\,', '; ')
				.replaceAll('\\pm ', '±')
				.split(',')
				.join(', ');
			html += `<span class="shape-math">((<i>k</i> = ${powers}), ${several[2]}, ${several[3]})</span>`;
		} else if (one) {
			html += `<span class="shape-math">(${one[1]}, ${one[2]}, ${one[3]})</span>`;
		} else return null;
	}
	return html;
}
