// A list of rows that all have the same fields, as one string: the names of the
// fields once, then the values of each row in that order. As a list of objects
// the page's data named every field again in every row, which for a table of a
// hundred results was more than the values themselves, and for the categories
// of a power several times more.
export type Packed<Row> = string & { readonly __row?: Row };

export function pack<Row extends object>(rows: readonly Row[]): Packed<Row> {
	const keys = [...new Set(rows.flatMap((row) => Object.keys(row)))];
	return JSON.stringify([
		keys,
		...rows.map((row) => keys.map((key) => (row as Record<string, unknown>)[key] ?? null))
	]);
}

export function unpack<Row>(text: Packed<Row>): Row[] {
	const [keys, ...rows] = JSON.parse(text) as [string[] | undefined, ...unknown[][]];
	if (!keys) return [];
	return rows.map(
		(values) => Object.fromEntries(keys.map((key, index) => [key, values[index]])) as Row
	);
}
