import { describe, expect, it } from 'vitest';
import {
	categoryEdges,
	gridRows,
	shapeAllowed,
	tableAccepts,
	tooPlentiful
} from './multigrade-limits';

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
		expect(shapeAllowed(edges, [3, 6], 3, 7)).toBe(true);
		expect(shapeAllowed(edges, [1, 3, 6], 3, 7)).toBe(true);
		expect(shapeAllowed(edges, [1, 3, 6], 3, 8)).toBe(false);
		expect(shapeAllowed(edges, [4, 6], 3, 8)).toBe(true);
		expect(shapeAllowed(edges, [3, 4, 6], 3, 11)).toBe(true);
		expect(shapeAllowed(edges, [3, 4, 6], 3, 12)).toBe(false);
	});

	it('goes on below the last row of categories from two powers on', () => {
		expect(shapeAllowed(edges, [1, 6], 4, 4)).toBe(false);
		expect(shapeAllowed(edges, [3, 6], 4, 6)).toBe(true);
		expect(shapeAllowed(edges, [3, 6], 4, 7)).toBe(false);
	});

	it('takes fewer terms than the smallest category of a row, from two powers on', () => {
		const withRow = categoryEdges([
			{ exponent: 10, left_count: 7, right_count: 8 },
			{ exponent: 10, left_count: 8, right_count: 9 }
		]);
		expect(shapeAllowed(withRow, [2, 4, 6, 8, 10], 8, 8)).toBe(true);
		expect(shapeAllowed(withRow, [10], 8, 8)).toBe(false);
	});

	it('keeps adding terms for four and more powers, without a jump', () => {
		// k = 1, 2, 3, 6: five more terms. Below the last row of categories the
		// edge is 1 for six terms a side, so 6 against 6 is the widest there.
		expect(shapeAllowed(edges, [1, 2, 3, 6], 6, 6)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 3, 6], 6, 7)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 18)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 19)).toBe(false);
	});

	it('knows no shapes for a largest power without categories', () => {
		expect(shapeAllowed(edges, [2, 7], 3, 4)).toBe(false);
	});

	it('refuses the shapes with too many solutions, with or without k = 1', () => {
		// k = 2, 6: 8 or 9 terms in all.
		expect(shapeAllowed(edges, [2, 6], 3, 4)).toBe(true);
		expect(shapeAllowed(edges, [2, 6], 3, 5)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 6], 4, 4)).toBe(false);
		expect(shapeAllowed(edges, [2, 6], 4, 5)).toBe(false);
		// k = 2, 4, 6: 4 against 4, 5 against 5, and 11, 12 or 13 terms in all.
		expect(shapeAllowed(edges, [2, 4, 6], 4, 4)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 4, 6], 5, 5)).toBe(false);
		expect(shapeAllowed(edges, [2, 4, 6], 4, 5)).toBe(true);
		expect(shapeAllowed(edges, [2, 4, 6], 5, 6)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 4, 6], 6, 7)).toBe(false);
		// Only for exactly these powers: a further power is a harder condition.
		expect(shapeAllowed(edges, [2, 3, 6], 4, 5)).toBe(true);
		expect(tooPlentiful([1, 3, 5], 4, 4)).toBe(true);
		expect(tooPlentiful([3, 5], 3, 6)).toBe(true);
		expect(tooPlentiful([3, 5], 3, 5)).toBe(false);
		expect(tooPlentiful([1, 2, 3, 5], 4, 4)).toBe(false);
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
	it('allows 2 against 3 or 4 terms, without any category, and no longer 3 against 3', () => {
		expect(shapeAllowed(edges, [2, 3], 2, 3)).toBe(true);
		expect(shapeAllowed(edges, [2, 3], 2, 4)).toBe(true);
		expect(shapeAllowed(edges, [2, 3], 3, 3)).toBe(false);
		expect(shapeAllowed(edges, [2, 3], 2, 5)).toBe(false);
		expect(shapeAllowed(edges, [1, 2, 3], 3, 4)).toBe(false);
		// One term against several, and 2 against 2, cannot happen.
		expect(shapeAllowed(edges, [2, 3], 1, 5)).toBe(false);
		expect(shapeAllowed(edges, [2, 3], 2, 2)).toBe(false);
		expect([...gridRows(edges, [2, 3])]).toEqual([[2, [3, 4]]]);
	});
});

describe('tableAccepts', () => {
	it('wants two powers besides k = 1 and a largest power the table covers', () => {
		expect(tableAccepts(edges, [2, 3], 2, 3)).toBe(true);
		expect(tableAccepts(edges, [1, 3], 2, 3)).toBe(false);
		expect(tableAccepts(edges, [2, 4], 2, 3)).toBe(false);
		expect(tableAccepts(edges, [3, 6], 3, 7)).toBe(true);
		expect(tableAccepts(edges, [2, 6], 3, 6)).toBe(false);
		expect(tableAccepts(edges, [1, 6], 3, 5)).toBe(false);
	});
});

describe('term caps of shapes', () => {
	it('takes k = ±1, 2, ±3, 4, 6 with 5 against 5 terms only below 200', async () => {
		const { cappedShape, capsOfSelection } = await import('./multigrade-limits');
		expect(cappedShape(',1s,2,3s,4,6,', 5, 5, 199n)).toBeNull();
		expect(cappedShape(',1s,2,3s,4,6,', 5, 5, 200n)).toContain('below 200');
		expect(cappedShape(',1,2,4,6,', 5, 5, 10n ** 9n)).toBeNull();
		expect(cappedShape(',1s,2,3s,4,6,', 5, 6, 10n ** 9n)).toBeNull();
		expect(capsOfSelection([2, 6], 5, 5)).toHaveLength(1);
		expect(capsOfSelection([1, 6], 5, 5)).toHaveLength(0);
	});
});
