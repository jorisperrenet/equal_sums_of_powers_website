import { describe, expect, it } from 'vitest';
import { paginationPages } from './pagination';

describe('paginationPages', () => {
	it('shows every page when there are few', () => {
		expect(paginationPages(2, 4)).toEqual([1, 2, 3, 4]);
	});

	it('leaves the last page out when there are many', () => {
		expect(paginationPages(1, 40)).toEqual([1, 2, 3, null]);
		expect(paginationPages(20, 40)).toEqual([1, null, 18, 19, 20, 21, 22, null]);
	});

	it('shows the last page once it is near', () => {
		expect(paginationPages(38, 40)).toEqual([1, null, 36, 37, 38, 39, 40]);
	});
});
