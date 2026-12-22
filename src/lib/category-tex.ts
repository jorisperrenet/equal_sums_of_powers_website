// The name and the equation of a category as TeX, for the selector's readout:
// "(6, 3, 3)" with a^6+b^6+c^6=d^6+e^6+f^6, or with indices once a side has
// more than four terms.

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

export function categoryEquationTex(category: TexCategory): string {
	const { exponent, left_count: left, right_count: right, format } = category;
	const letters = (amount: number, from: number) =>
		Array.from(
			{ length: amount },
			(_, index) => `${String.fromCharCode(97 + from + index)}^{${exponent}}`
		).join('+');
	const indexed = (amount: number, letter: string) =>
		`${letter}_1^{${exponent}}+\\cdots+${letter}_{${amount}}^{${exponent}}`;
	const one = left <= 4 ? letters(left, 0) : indexed(left, 'a');
	if (format === 'target') return `${one}=N`;
	const other =
		left <= 4 && right <= 4 ? letters(right, left) : indexed(right, left <= 4 ? 'x' : 'b');
	return `${one}=${other}${format === 'near_miss' ? '\\pm 1' : ''}`;
}
