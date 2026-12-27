import { describe, expect, it } from 'vitest';
import {
	indexableSelections,
	selectionAddress,
	selectionKey,
	writtenPowers
} from './multigrade-selections';

describe('selections of the Multigrade page that are pages of their own', () => {
	it('takes the powers that hold as written, in order', () => {
		expect(writtenPowers(6, '1s,2,3s,4')).toEqual([2, 4, 6]);
		expect(writtenPowers(5, '1,2,3')).toEqual([1, 2, 3, 5]);
	});

	it('lists each stored system alone and with each of its shapes', () => {
		const keys = indexableSelections([
			{ powers: [2, 4, 6], a: 5, b: 5 },
			{ powers: [6, 2, 4], a: 4, b: 4 },
			{ powers: [1, 6], a: 3, b: 3 }
		]);
		expect([...keys].sort()).toEqual(['2,4,6', '2,4,6|4,4', '2,4,6|5,5']);
		expect(keys.has(selectionKey([2, 4, 6], [5, 5]))).toBe(true);
		expect(keys.has(selectionKey([2, 6], null))).toBe(false);
	});

	it('writes the address the way the page links to it', () => {
		expect(selectionAddress('2,4,6|5,5')).toBe(
			'https://powersums.jorisperrenet.com/multigrade/?k=2,4,6&shape=5,5'
		);
		expect(selectionAddress('1,3,5')).toBe(
			'https://powersums.jorisperrenet.com/multigrade/?k=1,3,5'
		);
	});
});
