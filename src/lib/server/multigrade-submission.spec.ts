import { describe, expect, it } from 'vitest';
import { categoryEdges } from '$lib/multigrade-limits';
import { matchMultigrade } from './multigrade-submission';

// The equality categories of sixth powers; third powers have none.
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

describe('matchMultigrade', () => {
	it('takes a multigrade whose numbers of terms have no category', () => {
		// Holds for k = 1, 2, 4 and 6 (Chen Shuwen).
		const result = matchMultigrade(
			'43^6 + 33^6 + 29^6 + 14^6 + 2^6 = 42^6 + 37^6 + 22^6 + 19^6 + 1^6',
			edges
		);
		expect('match' in result && result.match.powers).toEqual([1, 2, 4, 6]);
		expect('match' in result && result.match.exponents).toBe(',1,2,4,6,');
	});

	it('takes third powers up to 3 against 3 terms', () => {
		const result = matchMultigrade('37^3 + 62^3 = 21^3 + 26^3 + 64^3', edges);
		expect('match' in result && result.match.powers).toEqual([2, 3]);
	});

	it('leaves an equation that holds for one power to the categories', () => {
		expect(matchMultigrade('3^3 + 4^3 + 5^3 = 6^3', edges)).toEqual({ reason: null });
	});

	it('says so when a multigrade has too many terms', () => {
		// k = 1, 2, 3 with 4 against 4 terms: third powers stop at 3 against 3.
		const result = matchMultigrade('12^3 + 8^3 + 5^3 + 1^3 = 11^3 + 10^3 + 3^3 + 2^3', edges);
		expect('reason' in result && result.reason).toMatch(
			/more terms than the Multigrade page takes/
		);
	});

	it('reports what the verifier finds wrong', () => {
		const result = matchMultigrade('37^3 + 62^3 = 21^3 + 26^3 + 65^3', edges);
		expect('reason' in result && result.reason).toBeTruthy();
	});
});
