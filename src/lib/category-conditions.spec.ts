import { describe, expect, it } from 'vitest';
import { LONE_TERM_PRIME_TO_7_CATEGORY, categoryCondition } from './category-conditions';

describe('category conditions', () => {
	const condition = categoryCondition(LONE_TERM_PRIME_TO_7_CATEGORY)!;

	it('accepts a lone term prime to 7 and rejects a multiple of 7', () => {
		expect(condition.check([1142n], [])).toBeNull();
		expect(condition.check([1141n], [])).toMatch(/1141 = 7 · 163/);
	});

	it('leaves other categories unrestricted', () => {
		expect(categoryCondition('6-3-3')).toBeUndefined();
	});
});

describe('closed categories', () => {
	it('refuses a submission to a closed category and none to an open one', async () => {
		const { closedCategory } = await import('./category-conditions');
		expect(closedCategory('11-9-10')).toContain('closed');
		expect(closedCategory('9-6-6')).toBeNull();
		expect(closedCategory('6-3-3')).toBeNull();
	});
});

describe('categories with a cap on new solutions', () => {
	it('takes a solution below the cap and refuses one that reaches it', async () => {
		const { cappedCategory } = await import('./category-conditions');
		expect(cappedCategory('9-6-6', 10n ** 12n - 1n)).toBeNull();
		expect(cappedCategory('9-6-6', 10n ** 12n)).toContain('below 10^12');
		expect(cappedCategory('9-5-7', 10n ** 20n)).toContain('parametric family');
		expect(cappedCategory('9-4-6', 10n ** 20n)).toBeNull();
		expect(cappedCategory('6-3-3', 10n ** 7n - 1n)).toBeNull();
		expect(cappedCategory('6-3-3', 10n ** 7n)).toContain('below 10^7');
		expect(cappedCategory('16-15-15', 79n)).toBeNull();
		expect(cappedCategory('16-15-15', 80n)).toContain('below 80');
		expect(cappedCategory('16-15-16', 59n)).toBeNull();
		expect(cappedCategory('16-15-17', 60n)).toContain('too plentiful');
		expect(cappedCategory('16-15-18', 60n)).toContain('below 60');
		expect(cappedCategory('16-14-18', 69n)).toBeNull();
		expect(cappedCategory('16-14-18', 70n)).toContain('below 70');
		expect(cappedCategory('16-14-14', 99n)).toBeNull();
		expect(cappedCategory('16-14-14', 100n)).toContain('below 100');
		expect(cappedCategory('16-13-18', 99n)).toBeNull();
		expect(cappedCategory('17-16-18', 89n)).toBeNull();
		expect(cappedCategory('17-16-18', 90n)).toContain('below 90');
		expect(cappedCategory('17-15-19', 90n)).toContain('too plentiful');
		expect(cappedCategory('17-14-20', 95n)).toContain('below 90');
		expect(cappedCategory('17-16-17', 89n)).toBeNull();
		expect(cappedCategory('17-16-17', 90n)).toContain('below 90');
		expect(cappedCategory('17-13-21', 95n)).toContain('too plentiful');
		expect(cappedCategory('17-11-23', 90n)).toContain('below 90');
		expect(cappedCategory('17-16-16', 95n)).toBeNull();
		expect(cappedCategory('18-16-18', 89n)).toBeNull();
		expect(cappedCategory('18-16-18', 90n)).toContain('below 90');
		expect(cappedCategory('18-16-17', 92n)).toContain('too plentiful');
		expect(cappedCategory('18-16-19', 90n)).toContain('below 90');
		expect(cappedCategory('18-16-16', 95n)).toBeNull();
	});
});
