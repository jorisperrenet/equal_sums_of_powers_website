import { describe, expect, it } from 'vitest';
import { categoryEdges } from '$lib/multigrade-limits';
import { resolveSignedLine, splitSignedLine } from '$lib/multigrade';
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
		// Holds for k = 2, 4 and 6, and for k = 1 with signs.
		const result = matchMultigrade(
			'23^6 + 19^6 + 13^6 + 6^6 = 22^6 + 21^6 + 9^6 + 8^6 + 5^6',
			edges
		);
		expect('match' in result && result.match.powers).toEqual([1, 2, 4, 6]);
		expect('match' in result && result.match.exponents).toBe(',1s,2,4,6,');
	});

	it('reads a line without powers for the largest power it holds for', () => {
		const bare = matchMultigrade('23 + 19 + 13 + 6 = 22 + 21 + 9 + 8 + 5', edges);
		expect('match' in bare && bare.match.exponents).toBe(',1s,2,4,6,');
		const spaced = matchMultigrade('23 19 13 6 = 22, 21, 9 | 8 | 5', edges);
		expect('match' in spaced && spaced.match.exponent).toBe(6);
		const ninth = matchMultigrade(
			'93 + 80 + 60 + 33 + 21 + 20 + 14 + 13 = 95 + 66 + 58 + 53 + 29 + 18 + 15',
			edges
		);
		// These test limits know sixth powers only, so it is refused, but as k = 1, 2, 9.
		expect('reason' in ninth && ninth.reason).toMatch(/k = 1, 2, 9 /);
		// Holds for no power from 2 to 20: nothing to say as a multigrade.
		expect(matchMultigrade('1 + 2 = 4 + 5 + 6', edges)).toEqual({ reason: null });
	});

	it('refuses a shape that is too plentiful', () => {
		// k = 1, 2, 4, 6 with 5 against 5 terms (Chen Shuwen).
		const result = matchMultigrade(
			'43^6 + 33^6 + 29^6 + 14^6 + 2^6 = 42^6 + 37^6 + 22^6 + 19^6 + 1^6',
			edges
		);
		expect('reason' in result && result.reason).toMatch(/too plentiful/);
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

	it('refuses a shape that has too many solutions', () => {
		// k = 1, 3, 5 with 3 against 6 terms: 9 terms in all.
		const result = matchMultigrade(
			'36^5 + 25^5 + 19^5 = 33^5 + 32^5 + 7^5 + 4^5 + 3^5 + 1^5',
			edges
		);
		expect('reason' in result && result.reason).toMatch(/too plentiful/);
	});

	it('reports what the verifier finds wrong', () => {
		const result = matchMultigrade('37^3 + 62^3 = 21^3 + 26^3 + 65^3', edges);
		expect('reason' in result && result.reason).toBeTruthy();
	});
});

describe('a line with signs', () => {
	// Fourth powers with categories up to 3 against 3 terms: 4 against 6 is none.
	const fourth = categoryEdges(
		[
			[2, 2],
			[2, 3],
			[3, 3]
		].map(([left_count, right_count]) => ({ exponent: 4, left_count, right_count }))
	);
	for (const power of [4, 5]) {
		it(`counts its signed powers in the limits when written in power ${power}`, () => {
			const written =
				[7, 7, 14, 14].map((t) => `${t}^${power}`).join(' + ') +
				' = ' +
				['(-1)', '2', '4', '10', '12', '15'].map((t) => `${t}^${power}`).join(' + ');
			const given = splitSignedLine(written)!;
			const resolved = resolveSignedLine(given.signs, power);
			if (typeof resolved === 'string') throw new Error(resolved);
			// It holds for k = 1, …, 5 with signs, and takes the limits of those five
			// powers without signs: 4 against 6 is fewer than 5 against 6.
			const result = matchMultigrade(resolved.line, fourth, resolved.signs);
			expect('reason' in result && result.reason).toMatch(/k = 1, 2, 3, 4, 5/);
		});
	}
});
