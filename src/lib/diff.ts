export type DiffLine = { type: 'same' | 'added' | 'removed'; text: string };

// Line diff by longest common subsequence. Posts are capped at 200,000
// characters, so the table stays small enough; very long inputs fall back to
// a plain "all removed, all added" result.
export function diffLines(before: string, after: string): DiffLine[] {
	const a = before.split('\n');
	const b = after.split('\n');
	if (a.length * b.length > 4_000_000) {
		return [
			...a.map((text) => ({ type: 'removed' as const, text })),
			...b.map((text) => ({ type: 'added' as const, text }))
		];
	}
	const width = b.length + 1;
	const table = new Uint32Array((a.length + 1) * width);
	for (let i = a.length - 1; i >= 0; i -= 1) {
		for (let j = b.length - 1; j >= 0; j -= 1) {
			table[i * width + j] =
				a[i] === b[j]
					? table[(i + 1) * width + j + 1] + 1
					: Math.max(table[(i + 1) * width + j], table[i * width + j + 1]);
		}
	}
	const result: DiffLine[] = [];
	let i = 0;
	let j = 0;
	while (i < a.length && j < b.length) {
		if (a[i] === b[j]) {
			result.push({ type: 'same', text: a[i] });
			i += 1;
			j += 1;
		} else if (table[(i + 1) * width + j] >= table[i * width + j + 1]) {
			result.push({ type: 'removed', text: a[i] });
			i += 1;
		} else {
			result.push({ type: 'added', text: b[j] });
			j += 1;
		}
	}
	while (i < a.length) result.push({ type: 'removed', text: a[i++] });
	while (j < b.length) result.push({ type: 'added', text: b[j++] });
	return result;
}
