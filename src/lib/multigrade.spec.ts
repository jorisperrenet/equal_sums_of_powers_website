import { describe, expect, it } from 'vitest';
import {
	alsoExponents,
	formatAlso,
	isAlsoToken,
	parseAlso,
	serializeAlso,
	signedForm,
	sharedSigns,
	splitSignedLine,
	alsoToken,
	resolveSignedLine,
	liftLine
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
		expect(found.map(formatAlso)).toEqual(['k = ±1', 'k = 2']);
		expect(parseAlso(null)).toEqual([]);
	});

	it('recognises filter tokens', () => {
		expect(['2', '1s', '12']).toSatisfy((tokens: string[]) => tokens.every(isAlsoToken));
		expect(['0', 's', '2x', '', '200']).toSatisfy((tokens: string[]) =>
			tokens.every((token) => !isAlsoToken(token))
		);
	});
});

describe('one choice of signs for every signed power', () => {
	const left = [21n, 16n, 15n, 8n, 2n];
	const right = [20n, 19n, 12n, 7n, 6n];

	it('is found for the solution of k = 2, 4, 6 by Chen Shuwen', () => {
		expect(sharedSigns(left, right, [1, 3])).toEqual({
			left: [21n, -16n, -15n, 8n, 2n],
			right: [20n, -19n, 12n, -7n, -6n]
		});
		expect(alsoExponents(left, right, 6)).toEqual([
			{ exponent: 1, signed: true },
			{ exponent: 2, signed: false },
			{ exponent: 3, signed: true },
			{ exponent: 4, signed: false }
		]);
	});

	it('is read from a line that gives the signs, for any number of terms', () => {
		const given = splitSignedLine(
			'21^6 + (-16)^6 + (−15)^6 + 8^6 + 2^6 = 20^6 + (-19)^6 + 12^6 + (-7)^6 + (-6)^6'
		);
		expect(given?.line).toBe('21^6 + 16^6 + 15^6 + 8^6 + 2^6 = 20^6 + 19^6 + 12^6 + 7^6 + 6^6');
		expect(given?.signs.left).toEqual([21n, -16n, -15n, 8n, 2n]);
		expect(alsoExponents(left, right, 6, given!.signs).filter((e) => e.signed)).toEqual([
			{ exponent: 1, signed: true },
			{ exponent: 3, signed: true }
		]);
		// Wrong signs find nothing signed, and no search replaces them.
		const wrong = splitSignedLine(
			'(-21)^6 + 16^6 + 15^6 + 8^6 + 2^6 = 20^6 + 19^6 + 12^6 + 7^6 + 6^6'
		);
		expect(alsoExponents(left, right, 6, wrong!.signs).filter((e) => e.signed)).toEqual([]);
		expect(splitSignedLine('21^6 + 16^6 = 20^6')).toBeNull();
	});
});

describe('resolveSignedLine', () => {
	const line = '7^5 + 7^5 + 14^5 + 14^5 = (-1)^5 + 2^5 + 4^5 + 10^5 + 12^5 + 15^5';
	it('stores a line written in an odd power under its largest plain power', () => {
		const given = splitSignedLine(line)!;
		const resolved = resolveSignedLine(given.signs, 5);
		if (typeof resolved === 'string') throw new Error(resolved);
		expect(resolved.exponent).toBe(4);
		expect(resolved.line).toBe('7^4 + 7^4 + 14^4 + 14^4 = 1^4 + 2^4 + 4^4 + 10^4 + 12^4 + 15^4');
		const [left, right] = resolved.line
			.split('=')
			.map((side) => side.split('+').map((term) => BigInt(term.trim().split('^')[0])));
		expect(alsoExponents(left, right, 4, resolved.signs).map(alsoToken)).toEqual([
			'1s',
			'2',
			'3s',
			'5s'
		]);
	});
	it('keeps the same result when written in an even power', () => {
		const given = splitSignedLine(line.replaceAll('^5', '^4'))!;
		const resolved = resolveSignedLine(given.signs, 4);
		if (typeof resolved === 'string') throw new Error(resolved);
		expect(resolved.exponent).toBe(4);
		expect(resolved.signs).not.toBeNull();
	});
	it('refuses a line that does not hold with its signs', () => {
		const given = splitSignedLine(line.replace('(-1)^5', '(-2)^5'))!;
		expect(resolveSignedLine(given.signs, 5)).toMatch(/does not hold/);
	});
	it('moves the negative terms across when only odd powers hold', () => {
		const given = splitSignedLine('(-3)^3 + 6^3 = 5^3 + 4^3')!;
		const resolved = resolveSignedLine(given.signs, 3);
		if (typeof resolved === 'string') throw new Error(resolved);
		expect(resolved).toEqual({ line: '6^3 = 5^3 + 4^3 + 3^3', signs: null, exponent: 3 });
	});
});

describe('liftLine', () => {
	it('moves a line to the largest power it holds for', () => {
		expect(liftLine('23^4 + 19^4 + 13^4 + 6^4 = 22^4 + 21^4 + 9^4 + 8^4 + 5^4')).toEqual({
			line: '23^6 + 19^6 + 13^6 + 6^6 = 22^6 + 21^6 + 9^6 + 8^6 + 5^6',
			from: 4,
			to: 6
		});
	});
	it('leaves a line that holds for no higher power', () => {
		expect(liftLine('23^6 + 19^6 + 13^6 + 6^6 = 22^6 + 21^6 + 9^6 + 8^6 + 5^6')).toBeNull();
		expect(liftLine('x^3 + 2^3 = 3^3')).toBeNull();
	});
});

describe('signed powers above the written one', () => {
	it('tests them with the signs found below', () => {
		const found = alsoExponents(big([7, 7, 14, 14]), big([1, 2, 4, 10, 12, 15]), 4);
		expect(found.map(alsoToken)).toEqual(['1s', '2', '3s', '5s']);
	});
});
