// How a list of powers is written when some of them hold only with signs.
//
// A solution holds for a power "with signs" when the power sums agree once some
// terms are given a minus sign. All such powers of one solution share one
// choice of signs: the signed terms are then an identity of their own, for the
// powers that hold as written and the signed ones together. The powers that
// hold as written come first, then after a semicolon, under one ±, the ones
// that need the signs:
//   ((k=2,4,6; ±1,3), 5, 5)
// is 21^k + 16^k + 15^k + 8^k + 2^k = 20^k + 19^k + 12^k + 7^k + 6^k for k = 2, 4, 6,
// which with 21 − 16 − 15 + 8 + 2 = 20 − 19 + 12 − 7 − 6 holds for k = 1 and 3
// as well. Stored lists mark a signed power with an s: ",1s,2,3s,4,".

export type PowerEntry = { exponent: number; signed: boolean };

export type PowerStyle = 'text' | 'compact' | 'tex';

const STYLES: Record<PowerStyle, { comma: string; semicolon: string; pm: string }> = {
	// 2, 4, 6; ±1, 3
	text: { comma: ', ', semicolon: '; ', pm: '±' },
	// 2,4,6; ±1,3: inside a shape, ((k=2,4,6; ±1,3), 5, 5)
	compact: { comma: ',', semicolon: '; ', pm: '±' },
	// 2,4,6;\,\pm 1,3
	tex: { comma: ',', semicolon: ';\\,', pm: '\\pm ' }
};

// The powers that hold as written and those that need the signs, each rising.
export function splitPowers(entries: PowerEntry[]): { plain: number[]; signed: number[] } {
	const rising = (list: number[]) => [...new Set(list)].sort((a, b) => a - b);
	return {
		plain: rising(entries.filter((entry) => !entry.signed).map((entry) => entry.exponent)),
		signed: rising(entries.filter((entry) => entry.signed).map((entry) => entry.exponent))
	};
}

export function writePowers(
	plain: number[],
	signed: number[] = [],
	style: PowerStyle = 'text'
): string {
	const { comma, semicolon, pm } = STYLES[style];
	const first = plain.join(comma);
	if (!signed.length) return first;
	const rest = `${pm}${signed.join(comma)}`;
	return first ? `${first}${semicolon}${rest}` : rest;
}

export function writeEntries(entries: PowerEntry[], style: PowerStyle = 'text'): string {
	const { plain, signed } = splitPowers(entries);
	return writePowers(plain, signed, style);
}

// The stored list ",1s,2,4," as entries.
export function storedEntries(stored: string | null | undefined): PowerEntry[] {
	return (stored ?? '')
		.split(',')
		.filter(Boolean)
		.map((token) => ({ exponent: Number.parseInt(token, 10), signed: token.endsWith('s') }));
}
