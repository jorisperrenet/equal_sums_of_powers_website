// Titles and descriptions of category pages as search engines show them.
// They lead with the equation the way people type and read it
// (a⁴+b⁴+c⁴=d⁴), then the number of known solutions, then a name people
// search for when the case has one. Kept apart from the page heading, which
// stays in the site's own (k, m, n) wording.
import { TARGET_MAX, TARGET_MIN } from './target-range';

export type SeoCategory = {
	id: string;
	exponent: number;
	left_count: number;
	right_count: number;
	format?: string;
};

const SUPERSCRIPT = '⁰¹²³⁴⁵⁶⁷⁸⁹';
const ORDINALS = [
	'',
	'first',
	'second',
	'third',
	'fourth',
	'fifth',
	'sixth',
	'seventh',
	'eighth',
	'ninth',
	'tenth',
	'eleventh',
	'twelfth',
	'thirteenth'
];
const NUMBERS = [
	'zero',
	'one',
	'two',
	'three',
	'four',
	'five',
	'six',
	'seven',
	'eight',
	'nine',
	'ten',
	'eleven',
	'twelve'
];

// Names under which a case is known and searched for.
const KNOWN_AS: Record<string, string> = {
	'4-1-3': "Euler's conjecture for fourth powers",
	'4-1-4': 'Jacobi–Madden and related elliptic families',
	'5-1-4': "counterexamples to Euler's sum of powers conjecture",
	'6-1-6': 'a sixth power as a sum of six sixth powers'
};

const superscript = (value: number) =>
	[...String(value)].map((digit) => SUPERSCRIPT[Number(digit)]).join('');
const ordinal = (exponent: number) => ORDINALS[exponent] ?? `${exponent}th`;
const number = (value: number) => NUMBERS[value] ?? String(value);
const count = (value: number) => value.toLocaleString('en');

function terms(amount: number, from: number, exponent: number): string {
	return Array.from(
		{ length: amount },
		(_, index) => `${String.fromCharCode(97 + from + index)}${superscript(exponent)}`
	).join('+');
}

// The equation with letters, larger side first; null when it would be too long to read.
export function categoryEquation(category: SeoCategory): string | null {
	const { exponent, left_count: left, right_count: right, format } = category;
	if (format === 'target') return left <= 7 ? `${terms(left, 0, exponent)} = N` : null;
	const [many, few] = left >= right ? [left, right] : [right, left];
	if (many + few > 8) return null;
	const equation = `${terms(many, 0, exponent)}=${terms(few, many, exponent)}`;
	return format === 'near_miss' ? `${equation}±1` : equation;
}

// The case in words: "one fourth power as a sum of three fourth powers".
export function categoryWords(category: SeoCategory): string {
	const { exponent, left_count: left, right_count: right, format } = category;
	const power = ordinal(exponent);
	if (format === 'target') {
		return `sums of ${number(left)} ${power} powers equal to a given integer N, ${TARGET_MIN} ≤ N ≤ ${TARGET_MAX}`;
	}
	const [few, many] = left <= right ? [left, right] : [right, left];
	const base =
		few === 1
			? `one ${power} power as a sum of ${number(many)} ${power} powers`
			: few === many
				? `two equal sums of ${number(few)} ${power} powers`
				: `${number(few)} ${power} powers equal to ${number(many)} ${power} powers`;
	return format === 'near_miss' ? `${base}, plus or minus 1` : base;
}

const capitalize = (text: string) => `${text[0].toUpperCase()}${text.slice(1)}`;

export function categorySearchTitle(
	category: SeoCategory,
	solutions: number,
	condition?: string | null
): string {
	const subject = categoryEquation(category) ?? capitalize(categoryWords(category));
	const restricted = condition ? `${subject}, ${condition}` : subject;
	if (solutions === 0) return `${restricted}: no solution known (open problem)`;
	const noun =
		category.format === 'near_miss'
			? solutions === 1
				? 'near miss'
				: 'near misses'
			: solutions === 1
				? 'known solution'
				: 'known solutions';
	const name = KNOWN_AS[category.id];
	return `${restricted}: ${count(solutions)} ${noun}${name ? ` (${name})` : ''}`;
}

export function categorySearchDescription(
	category: SeoCategory,
	solutions: number,
	page: number,
	pageSize: number,
	condition?: string | null
): string {
	const equation = categoryEquation(category);
	const words = categoryWords(category);
	const subject = `${equation ? `${equation}, ` : ''}${words}${condition ? `, ${condition}` : ''}`;
	if (solutions === 0) {
		return `No solution is known for ${subject}. Search bounds, related cases and open problems on equal sums of ${ordinal(category.exponent)} powers.`;
	}
	const start = (page - 1) * pageSize + 1;
	const end = Math.min(page * pageSize, solutions);
	const which =
		page === 1 && end === solutions
			? solutions === 1
				? 'The one known solution'
				: `All ${count(solutions)} known solutions`
			: `Solutions ${count(start)}–${count(end)} of the ${count(solutions)} known`;
	return `${which} of ${subject}. Every identity is verified exactly and listed with its discoverer, date, method and search bounds.`;
}
