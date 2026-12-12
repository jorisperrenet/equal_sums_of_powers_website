import { describe, expect, it } from 'vitest';
import { categoryEquation, categorySearchDescription, categorySearchTitle } from './category-seo';

const category = (id: string, format = 'equality') => {
	const [exponent, left, right] = id.split('-').map(Number);
	return { id, exponent, left_count: left, right_count: Number.isNaN(right) ? 1 : right, format };
};

describe('category titles for search engines', () => {
	it('leads with the equation, larger side first, and the count', () => {
		expect(categorySearchTitle(category('4-1-3'), 180)).toBe(
			"a⁴+b⁴+c⁴=d⁴: 180 known solutions (Euler's conjecture for fourth powers)"
		);
		expect(categorySearchTitle(category('6-2-5'), 377)).toBe(
			'a⁶+b⁶+c⁶+d⁶+e⁶=f⁶+g⁶: 377 known solutions'
		);
		expect(categoryEquation(category('13-3-2-pm1', 'near_miss'))).toBe('a¹³+b¹³+c¹³=d¹³+e¹³±1');
	});

	it('uses words for long cases and marks open ones', () => {
		expect(categorySearchTitle(category('10-1-12'), 1)).toBe(
			'One tenth power as a sum of twelve tenth powers: 1 known solution'
		);
		expect(categorySearchTitle(category('6-1-5'), 0)).toBe(
			'a⁶+b⁶+c⁶+d⁶+e⁶=f⁶: no solution known (open problem)'
		);
	});

	it('describes targets and later pages', () => {
		expect(categorySearchTitle(category('5-5-n', 'target'), 5531)).toBe(
			'a⁵+b⁵+c⁵+d⁵+e⁵ = N: 5,531 known solutions'
		);
		expect(categorySearchDescription(category('4-1-3'), 180, 2, 100)).toContain(
			'Solutions 101–180 of the 180 known of a⁴+b⁴+c⁴=d⁴, one fourth power as a sum of three fourth powers.'
		);
	});
});
