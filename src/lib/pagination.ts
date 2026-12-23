// The page numbers to show under a table: the first and those around the
// current one, with null where numbers are left out. The last page is not
// among them when there are many: the tables offer their rows in reverse order
// instead, which reads the end of a long table as cheaply as its start.
export function paginationPages(current: number, total: number): Array<number | null> {
	if (total <= 9) return Array.from({ length: total }, (_, index) => index + 1);
	const pages = new Set([1, current - 2, current - 1, current, current + 1, current + 2]);
	const visible = [...pages].filter((page) => page >= 1 && page <= total).sort((a, b) => a - b);
	const result: Array<number | null> = [];
	for (const page of visible) {
		if (result.length && page - (result.at(-1) as number) > 1) result.push(null);
		result.push(page);
	}
	if ((result.at(-1) as number) < total) result.push(null);
	return result;
}
