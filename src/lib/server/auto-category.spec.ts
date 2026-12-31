import { describe, expect, it } from 'vitest';
import { matchCategories } from './auto-category';
import type { CategoryShape } from './equations';

const categories: CategoryShape[] = [
	{ id: '5-1-4', exponent: 5, left_count: 1, right_count: 4, format: 'equality' },
	{ id: '5-2-3', exponent: 5, left_count: 2, right_count: 3, format: 'equality' },
	{
		id: '5-5-n',
		exponent: 5,
		left_count: 5,
		right_count: 1,
		format: 'target',
		notation: '(5, 5; N)'
	},
	{ id: '5-4-1-pm1', exponent: 5, left_count: 4, right_count: 1, format: 'near_miss' },
	{ id: '6-3-3', exponent: 6, left_count: 3, right_count: 3, format: 'equality' },
	{ id: '7-4-4', exponent: 7, left_count: 4, right_count: 4, format: 'equality' },
	{
		id: '7-7-n',
		exponent: 7,
		left_count: 7,
		right_count: 1,
		format: 'target',
		notation: '(7, 7; N)'
	}
];
const ids = (line: string) =>
	matchCategories(line, categories)
		.matches.map((match) => match.category.id)
		.sort();

describe('matchCategories', () => {
	it('finds the category of an equal sum without exponents', () => {
		expect(ids('3 + 19 + 22 = 10 + 15 + 23')).toEqual(['6-3-3']);
	});

	it('adds an equal sum of five fifth powers to the integer-target category as N = 0', () => {
		const found = matchCategories('144^5 = 133^5 + 110^5 + 84^5 + 27^5', categories);
		expect(found.matches.map((match) => match.category.id).sort()).toEqual(['5-1-4', '5-5-n']);
		const target = found.matches.find((match) => match.category.id === '5-5-n')!;
		expect(target.verified.equation).toBe('144 - 133 - 110 - 84 - 27 = 0');
	});

	it('goes from the N = 0 form back to the equal sum', () => {
		expect(ids('14132 - 14068 - 6237 - 5027 + 220 = 0')).toEqual(['5-2-3', '5-5-n']);
	});

	it('adds a near miss to the integer-target category as N = 1', () => {
		// 645^5 + 1523^5 + 1722^5 + 2506^5 = 2615^5 + 1
		expect(ids('645 + 1523 + 1722 + 2506 = 2615 + 1')).toEqual(['5-4-1-pm1', '5-5-n']);
	});

	it('keeps an ordinary integer-target row in its own category', () => {
		expect(ids('2^5 + 1^5 + 0 + 0 + 0 = 33')).toEqual(['5-5-n']);
	});

	it('explains an equation that is not equal', () => {
		const found = matchCategories('3 + 19 + 22 = 10 + 15 + 24', categories);
		expect(found.matches).toEqual([]);
		expect(found.reason).toBe('Not equal for any power from 2 to 20.');
	});

	it('says when no category has the shape', () => {
		const found = matchCategories('1^5 + 2^5 = 3^5 + 4^5 + 5^5 + 6^5 + 7^5 + 8^5', categories);
		expect(found.matches).toEqual([]);
		expect(found.reason).toMatch(/No category/);
	});
});

describe('shapeOf', () => {
	it('counts terms separated by spaces, commas, semicolons or bars', async () => {
		const { shapeOf } = await import('./auto-category');
		expect(shapeOf('27 84, 110 | 133 = 144^5')).toMatchObject({ left: 4, right: 1 });
		expect(shapeOf('27 84 110 133 = 144')?.holds).toEqual([5]);
		expect(shapeOf('23 19 13 6 = 22 21 9 8 5')?.holds).toEqual([2, 4, 6]);
		expect(shapeOf('27^5 + 84^5 + 110^5 + 133^5 = 144^5')?.holds).toBeNull();
		expect(shapeOf('-5 4 4 = 3')).toMatchObject({ left: 3, right: 1 });
		expect(shapeOf('4, -5; 4 = 3')).toMatchObject({ left: 3, right: 1 });
	});
});
