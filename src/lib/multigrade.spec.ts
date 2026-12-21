import { describe, expect, it } from 'vitest';
import {
	alsoExponents,
	formatAlso,
	isAlsoToken,
	parseAlso,
	serializeAlso,
	signedForm
} from './multigrade';

const big = (values: number[]) => values.map(BigInt);
const sum = (values: bigint[], exponent: number) =>
	values.reduce((total, value) => total + value ** BigInt(exponent), 0n);

describe('alsoExponents', () => {
	it('finds the squares of Subba Rao’s (6, 3, 3) solution', () => {
		expect(alsoExponents(big([23, 15, 10]), big([22, 19, 3]), 6)).toEqual([
			{ exponent: 2, signed: false }
		]);
	});

	it('finds every even exponent of the smallest (10, 6, 6) solution; signs are not tried for 12 terms', () => {
		const found = alsoExponents(
			big([151, 140, 127, 86, 61, 22]),
			big([148, 146, 121, 94, 47, 35]),
			10
		);
		expect(serializeAlso(found)).toBe(',2,4,6,8,');
	});

	it('finds k = 1 and k = 3 as displayed under an odd exponent', () => {
		const found = alsoExponents(big([698, 556, 443, 184]), big([673, 625, 353, 230]), 7);
		expect(serializeAlso(found)).toBe(',1,3,');
	});

	it('never changes signs under an odd exponent', () => {
		// 144^5 = 133^5 + 110^5 + 84^5 + 27^5; no lower exponent holds as displayed.
		expect(alsoExponents(big([144]), big([133, 110, 84, 27]), 5)).toEqual([]);
	});

	it('marks k = 1 as signed for Chen’s solution of h = 1, 2, 6', () => {
		const found = alsoExponents(big([405, 307, 140]), big([372, 371, 43]), 6);
		expect(serializeAlso(found)).toBe(',1s,2,');
	});

	it('returns nothing for an identity with no lower exponent', () => {
		// The first (6, 1, 6) solution has an odd sum of terms, so not even signs help.
		const left = [32673727n];
		const right = big([31884216, 21743400, 17333484, 16860816, 14329791, 10874440]);
		expect(serializeAlso(alsoExponents(left, right, 6))).toBeNull();
	});
});

describe('signedForm', () => {
	it('gives signs that balance the first powers', () => {
		const form = signedForm(big([405, 307, 140]), big([372, 371, 43]), 1);
		expect(form).not.toBeNull();
		expect(sum(form!.left, 1)).toBe(sum(form!.right, 1));
		expect(sum(form!.left, 6)).toBe(sum(form!.right, 6));
		expect(form!.left[0]).toBe(405n);
	});

	it('returns null when no choice of signs works', () => {
		expect(signedForm(big([3]), big([2, 2]), 1)).toBeNull();
	});
});

describe('stored form', () => {
	it('round-trips', () => {
		const found = parseAlso(',1s,2,');
		expect(found).toEqual([
			{ exponent: 1, signed: true },
			{ exponent: 2, signed: false }
		]);
		expect(serializeAlso(found)).toBe(',1s,2,');
		expect(found.map(formatAlso)).toEqual(['k = 1 (±)', 'k = 2']);
		expect(parseAlso(null)).toEqual([]);
	});

	it('recognises filter tokens', () => {
		expect(['2', '1s', '12']).toSatisfy((tokens: string[]) => tokens.every(isAlsoToken));
		expect(['0', 's', '2x', '', '200']).toSatisfy((tokens: string[]) =>
			tokens.every((token) => !isAlsoToken(token))
		);
	});
});
