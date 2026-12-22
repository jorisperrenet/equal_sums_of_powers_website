// Shared by the grids of counts: the category grid of a power and the grid of
// numbers of terms on the Multigrade page (styles: .category-matrix in
// layout.css).

// The width of a grid's row labels, in pixels (--matrix-side in layout.css).
export const MATRIX_SIDE = 30;

// The largest size of a cell: a grid of a few columns gets large cells, a wide
// one smaller ones.
export const matrixCell = (columns: number) => Math.max(26, Math.min(36, 44 - 2 * columns));

// 1,234 as "1.2k", so that a count fits its cell.
export function shortCount(count: number) {
	return count < 1000
		? String(count)
		: `${(count / 1000).toFixed(count < 10000 ? 1 : 0).replace(/\.0$/, '')}k`;
}

// Darker with more solutions, in four steps.
export function tint(count: number) {
	return count < 10 ? 't1' : count < 100 ? 't2' : count < 1000 ? 't3' : 't4';
}
