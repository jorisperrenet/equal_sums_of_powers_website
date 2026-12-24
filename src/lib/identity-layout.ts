// One layout for the identity of every parameterization.
//
// A family states its identity as a list of definitions (auxiliary quantities,
// then the terms x_1, x_2, ... of the left side, then the terms y_1, y_2, ... of
// the right side) followed by the equation. As written in the text, the
// definitions sit in one alignment, where a long first row pushes a short last
// one far to the right. Here they are laid out again, the same way for every
// family:
//
//   P = ...,  Q = ...                 the auxiliaries, in a grid of their own
//
//   x_1 = ...,   x_2 = ...,           the terms of the left side, then those of
//                                     the right side, in one grid: each column
//   y_1 = ...,   y_2 = ...,           aligned at its "=", the two sides set apart
//   y_3 = ...
//
//           x_1^k + x_2^k = ...       the equation, centred beneath
//
// with as many columns as the longest definition of a grid allows. Text that is
// not of this form is returned as it is.

// The parts of `text` separated by `separator` outside braces and environments.
function splitOutside(text: string, separator: '&' | '\\\\'): string[] | null {
	const parts: string[] = [];
	let depth = 0;
	let start = 0;
	for (let at = 0; at < text.length; at += 1) {
		const char = text[at];
		if (char === '\\') {
			if (text.startsWith('\\begin{', at)) depth += 1;
			else if (text.startsWith('\\end{', at)) depth -= 1;
			else if (separator === '\\\\' && depth === 0 && text[at + 1] === '\\') {
				parts.push(text.slice(start, at));
				// A row end may carry a length: \\[6pt].
				const length = /^\\\\\[[^\]]*\]/.exec(text.slice(at));
				at += length ? length[0].length - 1 : 1;
				start = at + 1;
				continue;
			}
			// Any other command or escaped character: skip the next character.
			at += 1;
		} else if (char === '{') depth += 1;
		else if (char === '}') depth -= 1;
		else if (separator === '&' && char === '&' && depth === 0) {
			parts.push(text.slice(start, at));
			start = at + 1;
		}
		if (depth < 0) return null;
	}
	if (depth !== 0) return null;
	parts.push(text.slice(start));
	return parts;
}

type Definition = { left: string; right: string };

// The definitions of an alignment body "x_1&=a, & x_2&=b,\\ y_1&=c".
function definitions(body: string): Definition[] | null {
	const rows = splitOutside(body, '\\\\');
	if (!rows) return null;
	const found: Definition[] = [];
	for (const row of rows) {
		if (!row.trim()) continue;
		const cells = splitOutside(row, '&');
		if (!cells) return null;
		// Empty cells that only fill the row up.
		while (cells.length && !cells[cells.length - 1].trim()) cells.pop();
		if (cells.length % 2 !== 0) return null;
		for (let at = 0; at < cells.length; at += 2) {
			const left = cells[at].trim();
			const right = cells[at + 1].trim();
			if (!left && !right.startsWith('=') && found.length) {
				// The rest of a long definition, continued on a row of its own.
				const rest = right
					.replace(/^\\q?quad\s*/, '')
					.replace(/,$/, '')
					.trim();
				found[found.length - 1].right += ` ${rest}`;
				continue;
			}
			if (!left || !right.startsWith('=')) return null;
			found.push({ left, right: right.slice(1).trim().replace(/,$/, '').trim() });
		}
	}
	return found.length ? found : null;
}

// How wide a definition is, roughly: its text without the commands that take
// no room.
function width({ left, right }: Definition): number {
	return `${left}=${right}`
		.replace(/\\(bigl|bigr|Bigl|Bigr|left|right|,|;|!|quad|qquad)\b/g, '')
		.replace(/\\[a-zA-Z]+/g, 'M')
		.replace(/[{}^_\s]/g, '').length;
}

function columnsFor(group: Definition[]): number {
	const widest = Math.max(...group.map(width));
	return widest > 30 ? 1 : widest > 19 ? 2 : widest > 11 ? 3 : 4;
}

// A row end that sets two blocks apart. A length after a row end adds nothing
// under a tall row (KaTeX only makes sure the row is that deep), so the gap is
// an empty row, pulled in so that it is about half a line.
const APART = '\\\\[-0.3em] &\\\\[-0.3em] ';

// One grid for several groups of definitions: every group starts a new row,
// the groups are set apart, and all share the columns, each aligned at "=".
function grid(groups: Definition[][], closing: boolean): string {
	const all = groups.flat();
	const columns = Math.min(columnsFor(all), Math.max(...groups.map((group) => group.length)));
	const blocks = groups.map((group, which) => {
		const rows: string[] = [];
		for (let at = 0; at < group.length; at += columns) {
			rows.push(
				group
					.slice(at, at + columns)
					.map(({ left, right }, index) => {
						const final = closing && which === groups.length - 1 && at + index === group.length - 1;
						return `${left}&=${right}${final ? '' : ','}`;
					})
					.join(' &\\qquad ')
			);
		}
		return rows.join('\\\\[2pt] ');
	});
	return `\\begin{alignedat}{${columns}}${blocks.join(APART)}\\end{alignedat}`;
}

const SHAPES = [
	// As the seed of the first families wrote it.
	/^\s*\\begin\{gathered\}\s*\\begin\{aligned\}([\s\S]*)\\end\{aligned\}\s*\\\\(?:\[[^\]]*\])?\s*([\s\S]*?)\\end\{gathered\}\s*$/,
	// As a family is typed: the definitions, then the equation on the same line.
	/^\s*\\begin\{aligned\}([\s\S]*)\\end\{aligned\}\s*\\q?quad\s*([\s\S]+?)\s*$/
];

export function layoutIdentity(tex: string): string {
	for (const shape of SHAPES) {
		const match = shape.exec(tex);
		if (!match) continue;
		const all = definitions(match[1]);
		if (!all) return tex;
		const isTerm = (letter: string) => (definition: Definition) =>
			new RegExp(`^${letter}(_|$)`).test(definition.left);
		const left = all.filter(isTerm('x'));
		const right = all.filter(isTerm('y'));
		// Only identities stated with terms x and y are laid out again.
		if (!left.length || (!right.length && !left.some(({ right: text }) => /\by_/.test(text))))
			return tex;
		const auxiliary = all.filter(
			(definition) => !isTerm('x')(definition) && !isTerm('y')(definition)
		);
		// The auxiliaries have a grid of their own; the terms of the two sides share
		// one, so that their columns stand under each other.
		const terms = [left, right].filter((group) => group.length);
		const grids = [
			...(auxiliary.length ? [`&${grid([auxiliary], false)}`] : []),
			`&${grid(terms, true)}`
		];
		return `\\begin{gathered}\\begin{aligned}${grids.join(APART)}\\end{aligned}\\\\[-0.2em] \\\\[-0.2em] ${match[2].trim()}\\end{gathered}`;
	}
	return tex;
}
