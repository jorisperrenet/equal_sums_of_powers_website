// The name and the equation of a category as TeX, for the selector's readout:
// "(6, 3, 3)" with x_1^6+x_2^6+x_3^6=y_1^6+y_2^6+y_3^6.

export type TexCategory = {
	exponent: number;
	left_count: number;
	right_count: number;
	format?: 'equality' | 'near_miss' | 'target';
	notation?: string | null;
};

export function categoryLabelTex(category: TexCategory): string {
	const label =
		category.notation ?? `(${category.exponent}, ${category.left_count}, ${category.right_count})`;
	return label.replaceAll('∤', '\\nmid ').replaceAll('±', '\\pm ').replaceAll(';', ';\\,');
}

// One side of the equation: every term written out up to four terms, the first
// and the last with dots between them beyond that. The letters are those of the
// notation on the home page: x on the left, y on the right.
function sideTerms(amount: number): (number | null)[] {
	return amount <= 4 ? Array.from({ length: amount }, (_, index) => index + 1) : [1, null, amount];
}

export function categoryEquationTex(category: TexCategory): string {
	const { exponent, left_count: left, right_count: right, format } = category;
	const side = (amount: number, letter: string) =>
		sideTerms(amount)
			.map((index) => (index === null ? '\\cdots' : `${letter}_{${index}}^{${exponent}}`))
			.join('+');
	if (format === 'target') return `${side(left, 'x')}=N`;
	return `${side(left, 'x')}=${side(right, 'y')}${format === 'near_miss' ? '\\pm 1' : ''}`;
}

// The same equation as plain markup, shown until KaTeX has loaded.
export function categoryEquationHtml(category: TexCategory): string {
	const { exponent, left_count: left, right_count: right, format } = category;
	const side = (amount: number, letter: string) =>
		sideTerms(amount)
			.map((index) =>
				index === null ? '⋯' : `<i>${letter}</i><sub>${index}</sub><sup>${exponent}</sup>`
			)
			.join(' + ');
	if (format === 'target') return `${side(left, 'x')} = <i>N</i>`;
	return `${side(left, 'x')} = ${side(right, 'y')}${format === 'near_miss' ? ' ± 1' : ''}`;
}

// The equation of a multigrade for the readout of the Multigrade page:
// x_1^k+x_2^k+x_3^k=y_1^k+\cdots+y_5^k, k=2,6. Without numbers of terms the
// sides run to x_a and y_b. Several sets of powers are joined by "or".
export function multigradeEquationTex(shape: [number, number] | null, powerSets: string[]) {
	const side = (amount: number | null, letter: string, last: string) =>
		amount === null
			? `${letter}_{1}^{k}+\\cdots+${letter}_{${last}}^{k}`
			: sideTerms(amount)
					.map((index) => (index === null ? '\\cdots' : `${letter}_{${index}}^{k}`))
					.join('+');
	const powers = powerSets.map((set) => `k=${set.replaceAll(' ', '')}`).join('\\text{ or }');
	return `${side(shape?.[0] ?? null, 'x', 'a')}=${side(shape?.[1] ?? null, 'y', 'b')},\\quad ${powers}`;
}
