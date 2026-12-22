import { describe, expect, it } from 'vitest';
import { categoryEdges, gridRows, shapeAllowed, tableAccepts } from './multigrade-limits';

// The equality categories of sixth powers: (6,1,5), (6,1,6), (6,2,4), (6,2,5), (6,3,3), (6,3,4).
const edges = categoryEdges(
	[
		[1, 5],
		[1, 6],
		[2, 4],
		[2, 5],
		[3, 3],
		[3, 4]
	].map(([left_count, right_count]) => ({ exponent: 6, left_count, right_count }))
);

describe('shapeAllowed', () => {
	it('gives one power, with or without k = 1, the shapes of the categories', () => {
		expect(shapeAllowed(edges, [1, 6], 3, 4)).toBe(true);
		expect(shapeAllowed(edges, [1, 6], 3, 5)).toBe(false);
		expect(shapeAllowed(edges, [6], 2, 3)).toBe(false);
	});

	it('allows j more terms for each further power j besides k = 1', () => {
		expect(shapeAllowed(edges, [2, 6], 3, 6)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 6], 3, 6)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 6], 3, 7)).toBe(false);
		expect(shapeAllowed(edges, [4, 6], 3, 8)).toBe(true);
		expect(shapeAllowed(edges, [2, 4, 6], 3, 10)).toBe(true);
		expect(shapeAllowed(edges, [2, 4, 6], 3, 11)).toBe(false);
	});

	it('goes on below the last row of categories from two powers on', () => {
		expect(shapeAllowed(edges, [1, 6], 4, 4)).toBe(false);
		expect(shapeAllowed(edges, [2, 6], 4, 5)).toBe(true);
		expect(shapeAllowed(edges, [2, 6], 4, 6)).toBe(false);
	});

	it('keeps adding terms for four and more powers, without a jump', () => {
		// k = 1, 2, 4, 6: six more terms. Below the last row of categories the
		// edge is 1 for six terms a side, so 6 against 7 is the widest there.
		expect(shapeAllowed(edges, [1, 2, 4, 6], 6, 7)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 4, 6], 6, 8)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 18)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 19)).toBe(false);
	});

	it('knows no shapes for a largest power without categories', () => {
		expect(shapeAllowed(edges, [2, 7], 3, 4)).toBe(false);
	});
});

describe('gridRows', () => {
	it('starts each row at the fewest terms of the largest power picked', () => {
		const rows = gridRows(edges, [2, 6]);
		expect(rows.get(1)).toEqual([5, 8]);
		expect(rows.get(3)).toEqual([3, 6]);
		expect(rows.get(4)).toEqual([4, 5]);
		expect(rows.has(5)).toBe(false);
	});

	it('widens with every power picked', () => {
		const rows = gridRows(edges, [1, 2, 4, 6]);
		expect(rows.get(1)).toEqual([5, 12]);
		expect(rows.get(6)).toEqual([6, 7]);
		expect(rows.has(7)).toBe(false);
	});
});

describe('third powers', () => {
	it('allows 2 against 3 or 4 terms and 3 against 3, without any category', () => {
		expect(shapeAllowed(edges, [2, 3], 2, 3)).toBe(true);
		expect(shapeAllowed(edges, [2, 3], 2, 4)).toBe(true);
		expect(shapeAllowed(edges, [2, 3], 3, 3)).toBe(true);
		expect(shapeAllowed(edges, [2, 3], 2, 5)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 3], 3, 4)).toBe(false);
		// One term against several, and 2 against 2, cannot happen.
		expect(shapeAllowed(edges, [2, 3], 1, 5)).toBe(false);
		expect(shapeAllowed(edges, [2, 3], 2, 2)).toBe(false);
		expect([...gridRows(edges, [2, 3])]).toEqual([
			[2, [3, 4]],
			[3, [3, 3]]
		]);
	});
});

describe('tableAccepts', () => {
	it('wants two powers besides k = 1 and a largest power the table covers', () => {
		expect(tableAccepts(edges, [2, 3], 2, 3)).toBe(true);
		expect(tableAccepts(edges, [1, 3], 2, 3)).toBe(false);
		expect(tableAccepts(edges, [2, 4], 2, 3)).toBe(false);
		expect(tableAccepts(edges, [2, 6], 3, 6)).toBe(true);
		expect(tableAccepts(edges, [1, 6], 3, 5)).toBe(false);
	});
});
