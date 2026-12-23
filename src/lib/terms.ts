// Terms are stored as JSON arrays in submissions.left_terms/right_terms. A term
// that fits a JavaScript number exactly (|x| ≤ 2^53 − 1) is a JSON number, as
// it always has been; a larger one is a JSON string of its decimal digits,
// because JSON parsers, D1 included, read big numbers as lossy floats. Each
// term therefore has exactly one stored form, which keeps
// UNIQUE(category_id, left_terms, right_terms) meaningful.
export const MAX_TERM_DIGITS = 100;

const MAX_SAFE = BigInt(Number.MAX_SAFE_INTEGER);
const CANONICAL_DECIMAL = /^-?[1-9]\d*$/;

function absolute(value: bigint) {
	return value < 0n ? -value : value;
}

export function parseStoredTerms(value: string): bigint[] {
	const parsed: unknown = JSON.parse(value);
	if (!Array.isArray(parsed)) throw new Error(`Terms ${value} are not a JSON array.`);
	return parsed.map((term: unknown) => {
		if (typeof term === 'number') {
			if (!Number.isSafeInteger(term)) throw new Error(`Term ${term} is not a safe integer.`);
			return BigInt(term);
		}
		if (typeof term === 'string' && CANONICAL_DECIMAL.test(term)) {
			const number = BigInt(term);
			if (absolute(number) > MAX_SAFE) return number;
		}
		throw new Error(`Term ${JSON.stringify(term)} is not in canonical stored form.`);
	});
}

export function serializeTerms(values: bigint[]) {
	return `[${values.map((value) => (absolute(value) > MAX_SAFE ? `"${value}"` : `${value}`)).join(',')}]`;
}

// The sort key stored in max_term (migration 0030): the largest absolute term
// as a number while it fits one exactly, otherwise 'LLL:digits' with the number
// of digits in front, so that text order is numeric order.
export function maxTermKey(values: bigint[]): number | string {
	const largest = values.reduce((most, value) => {
		const size = absolute(value);
		return size > most ? size : most;
	}, 0n);
	if (largest <= MAX_SAFE) return Number(largest);
	const digits = largest.toString();
	return `${String(digits.length).padStart(3, '0')}:${digits}`;
}

// A moment in the form dates are stored in: "2026-12-23T10:15:00Z".
export function storedTimestamp(date = new Date()) {
	return `${date.toISOString().slice(0, 19)}Z`;
}
