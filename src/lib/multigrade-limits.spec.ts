import { describe, expect, it } from 'vitest';
import {
	balancedTotal,
	cappedShape,
	categoryEdges,
	extraTerms,
	gridRows,
	possibleShape,
	possibleSignedShape,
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

	// The balanced total of these categories is 7 (3 against 4), so the bonus for
	// lopsided shapes is round(4.9 * 0.6^(a - 1)): 5, 3, 2, 1, 1, then 0.
	it('allows a + b up to the curve of the largest power plus the further powers', () => {
		expect(balancedTotal(edges, 6)).toBe(7);
		// k = 3, 6: 0.7 * 3 rounded up, 3 more terms.
		expect(extraTerms([3, 6])).toBe(3);
		expect(shapeAllowed(edges, [3, 6], 3, 9)).toBe(true);
		expect(shapeAllowed(edges, [3, 6], 3, 10)).toBe(false);
		expect(shapeAllowed(edges, [1, 3, 6], 1, 14)).toBe(true);
		expect(shapeAllowed(edges, [1, 3, 6], 1, 15)).toBe(false);
		expect(shapeAllowed(edges, [3, 6], 5, 6)).toBe(true);
		expect(shapeAllowed(edges, [3, 6], 5, 7)).toBe(false);
	});

	it('counts each further power at 0.6 of the one before', () => {
		// k = 3, 4, 6: 0.7 * (4 + 0.6 * 3) = 4.06, so 5 more terms.
		expect(extraTerms([3, 4, 6])).toBe(5);
		expect(shapeAllowed(edges, [3, 4, 6], 3, 11)).toBe(true);
		expect(shapeAllowed(edges, [3, 4, 6], 3, 12)).toBe(false);
		// k = 1, ..., 6: 0.7 * (5 + 0.6 * 4 + 0.36 * 3 + 0.216 * 2) = 6.24, so 7.
		expect(extraTerms([1, 2, 3, 4, 5, 6])).toBe(7);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 13)).toBe(true);
		expect(shapeAllowed(edges, [1, 2, 3, 4, 5, 6], 3, 14)).toBe(false);
	});

	it('takes fewer terms than the smallest category of a row, from two powers on', () => {
		const withRow = categoryEdges([
			{ exponent: 10, left_count: 7, right_count: 8 },
			{ exponent: 10, left_count: 8, right_count: 9 }
		]);
		expect(shapeAllowed(withRow, [2, 4, 6, 8, 10], 8, 8)).toBe(true);
		expect(shapeAllowed(withRow, [10], 8, 8)).toBe(false);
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
		// Further diagonals closed too, except shapes capped on exactly the powers.
		expect(tooPlentiful([2, 6], 6, 7)).toBe(true);
		expect(tooPlentiful([3, 5], 5, 6)).toBe(true);
		expect(tooPlentiful([2, 4, 6], 7, 8)).toBe(true);
		expect(tooPlentiful([1, 3, 5], 4, 6)).toBe(false);
		expect(tooPlentiful([1, 3, 5], 5, 5)).toBe(false);
		expect(tooPlentiful([3, 5], 5, 5)).toBe(true);
	});
});

describe('gridRows', () => {
	it('follows the curve of the largest power picked, from a against a', () => {
		// k = 2, 6: 2 more terms.
		const rows = gridRows(edges, [2, 6]);
		// Two powers need 2 terms on the shorter side and 3 on the longer.
		expect(rows.has(1)).toBe(false);
		expect(rows.get(2)).toEqual([3, 10]);
		expect(rows.get(3)).toEqual([3, 8]);
		expect(rows.get(4)).toEqual([4, 6]);
		expect(rows.get(5)).toEqual([5, 5]);
		expect(rows.has(6)).toBe(false);
	});

	it('widens with every power picked', () => {
		// k = 1, 2, 4, 6: 0.7 * (4 + 0.6 * 2) rounded up, 4 more terms.
		const rows = gridRows(edges, [1, 2, 4, 6]);
		// Four powers need 4 terms on the shorter side and 5 on the longer.
		expect(rows.has(3)).toBe(false);
		expect(rows.get(4)).toEqual([5, 8]);
		expect(rows.get(5)).toEqual([5, 7]);
		expect(rows.has(6)).toBe(false);
	});

	it('gives one power the rows of its categories', () => {
		expect([...gridRows(edges, [1, 6])]).toEqual([
			[2, [4, 5]],
			[3, [3, 4]]
		]);
	});
});

describe('possibleShape', () => {
	it('needs m terms on the shorter side and m + 1 on the longer', () => {
		expect(possibleShape(2, 2, 3)).toBe(true);
		expect(possibleShape(2, 1, 5)).toBe(false);
		expect(possibleShape(2, 2, 2)).toBe(false);
		expect(possibleShape(3, 3, 3)).toBe(false);
		expect(possibleShape(3, 3, 4)).toBe(true);
		expect(possibleShape(8, 4, 20)).toBe(false);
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
		// Three powers need 3 terms on the shorter side.
		expect([...gridRows(edges, [1, 2, 3])]).toEqual([]);
	});
});

describe('tableAccepts', () => {
	it('wants two powers besides k = 1 and an allowed shape', () => {
		expect(tableAccepts(edges, [2, 3], 2, 3)).toBe(true);
		expect(tableAccepts(edges, [1, 3], 2, 3)).toBe(false);
		// Fourth powers are taken too, along the curve of their categories (1, 3)
		// and (1, 4); 3 against 3 for k = 2, 4 is taken below its cap.
		const fourth = categoryEdges([
			{ exponent: 4, left_count: 1, right_count: 3 },
			{ exponent: 4, left_count: 1, right_count: 4 }
		]);
		expect(tableAccepts(fourth, [2, 4], 2, 3)).toBe(true);
		expect(tableAccepts(fourth, [2, 4], 3, 3)).toBe(true);
		expect(cappedShape(',2,4,', 3, 3, 50n)).toContain('below 50');
		expect(cappedShape(',1s,2,4,', 3, 3, 49n)).toBeNull();
		expect(cappedShape(',1s,2,4,', 3, 3, 50n)).toContain('below 50');
		expect(tableAccepts(fourth, [2, 4], 3, 4)).toBe(true);
		expect(tableAccepts(fourth, [1, 2, 3, 4], 5, 5)).toBe(false);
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
		// A cap reaches every part of its powers, signed or not; the most
		// limiting one counts.
		// ((k=±1,±3,±5),5,5): 300 of k = 1, 3, 5 before 1,000 and 3,000.
		expect(capsOfSelection([1, 3, 5], 5, 5, true).map((entry) => entry.cap)).toEqual([300n]);
		expect(capsOfSelection([1, 2, 3, 4, 6], 5, 5, true)).toHaveLength(1);
		expect(capsOfSelection([2, 4, 6], 5, 5)).toHaveLength(1);
		expect(capsOfSelection([1, 3, 7], 6, 6).map((entry) => entry.cap)).toEqual([1000n]);
		// Plain members of a family fill the signed cells too.
		expect(capsOfSelection([1, 3, 5, 7], 6, 6, true)).toHaveLength(1);
		// Never solutions for more powers than the cap's.
		expect(capsOfSelection([1, 2, 3, 4, 6], 5, 5)).toHaveLength(0);
		expect(capsOfSelection([2, 4, 3], 5, 5, true).map((entry) => entry.cap)).toEqual([200n]);
		expect(capsOfSelection([1, 2, 4], 3, 3, true).map((entry) => entry.cap)).toEqual([50n]);
		expect(capsOfSelection([2, 4, 6], 4, 4)).toHaveLength(0);
		expect(capsOfSelection([1, 2, 3, 4, 5, 6, 7, 8, 9], 9, 11)).toHaveLength(0);
		expect(capsOfSelection([1, 2, 4], 4, 4).map((entry) => entry.exponents)).toEqual(['1,2,4']);
		expect(capsOfSelection([2, 4], 4, 4).map((entry) => entry.cap)).toEqual([50n]);
		expect(capsOfSelection([1, 3], 5, 5).map((entry) => entry.cap)).toEqual([300n]);
		expect(cappedShape(',1,2,4,', 4, 4, 59n)).toBeNull();
		expect(cappedShape(',1,2,4,', 4, 4, 60n)).toContain('below 60');
		expect(cappedShape(',3s,4,', 4, 5, 29n)).toBeNull();
		expect(cappedShape(',3s,4,', 4, 5, 30n)).toContain('below 30');
		expect(cappedShape(',3,4,', 4, 5, 100n)).toBeNull();
		expect(cappedShape(',1,3,7,', 6, 6, 1000n)).toContain('below 1,000');
		expect(cappedShape(',1s,3,7,', 6, 6, 1000n)).toContain('below 1,000');
		expect(cappedShape(',1,2,3,4,6,', 5, 5, 10n ** 9n)).toBeNull();
	});
});

describe('possibleSignedShape', () => {
	it('follows the bounds with signs', () => {
		// ((k=2; ±1,3,5), 3, 4) of Chen Shuwen: 7 = 2 * 3 + 1 terms.
		expect(possibleSignedShape([1, 2, 3, 5], 3, 4)).toBe(true);
		expect(possibleSignedShape([1, 2, 3, 5], 3, 3)).toBe(false);
		// ((k=2,4; ±1,3,5), 4, 6): below 5 against 6, allowed with signs.
		expect(possibleSignedShape([1, 2, 3, 4, 5], 4, 6)).toBe(true);
		expect(possibleSignedShape([2, 4, 6], 2, 4)).toBe(false);
	});
});
