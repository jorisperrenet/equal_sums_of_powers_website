import { describe, expect, it } from 'vitest';
import { formulaTarget, knownCubeFormula } from './cube-formulas';
import { parseAndVerify } from './server/equations';

const cubes = {
	id: '3-3-n',
	exponent: 3,
	left_count: 3,
	right_count: 1,
	format: 'target' as const
};

describe('formulas for three cubes', () => {
	it('recognises cubes and twice cubes as the targets with formulas', () => {
		expect(formulaTarget(27n)).toEqual({ kind: 'cube', a: 3n });
		expect(formulaTarget(128n)).toEqual({ kind: 'twice', a: 4n });
		expect(formulaTarget(42n)).toBeNull();
		expect(formulaTarget(0n)).toBeNull();
	});

	it('finds the formula of Mahler in any order of the terms, scaled or not', () => {
		expect(knownCubeFormula([9n, -6n, -8n], 1n)).toBe('Mahler (1936)');
		expect(knownCubeFormula([-71n, 144n, -138n], 1n)).toBe('Mahler (1936)');
		expect(knownCubeFormula([18n, -12n, -16n], 8n)).toBe('Mahler (1936)');
		// t = -1
		expect(knownCubeFormula([9n, -12n, 10n], 1n)).toBe('Mahler (1936)');
	});

	it('finds the formula of Werebrusov, with a fraction for t as well', () => {
		expect(knownCubeFormula([7n, -5n, -6n], 2n)).toBe('Werebrusov (1908)');
		expect(knownCubeFormula([49n, -47n, -24n], 2n)).toBe('Werebrusov (1908)');
		expect(knownCubeFormula([7n, 1n, -6n], 128n)).toBe('Werebrusov (1908)');
	});

	it('leaves alone what the formulas do not give', () => {
		expect(knownCubeFormula([-249n, 235n, 135n], 1n)).toBeNull();
		expect(knownCubeFormula([1214928n, 3480205n, -3528875n], 2n)).toBeNull();
		expect(knownCubeFormula([1n, 0n, 0n], 1n)).toBeNull();
		expect(knownCubeFormula([2n, 2n, 0n], 16n)).toBeNull();
		expect(knownCubeFormula([9n, -6n, -8n], 42n)).toBeNull();
	});

	it('takes a formula solution below the cap in the form', () => {
		expect(parseAndVerify('(3,3;N) 1=144-138-71', cubes).equation).toContain('= 1');
		expect(parseAndVerify('(3,3;N) 2=49-47-24', cubes).equation).toContain('= 2');
	});

	it('caps the terms for a cube target only', () => {
		// Two solutions of 1 from Ramanujan's recurrence, with 5 and 16 digits.
		const within = '(3,3;N) 1=11161+11468-14258';
		expect(parseAndVerify(within, cubes).equation).toContain('= 1');
		const beyond = '(3,3;N) 1=3645969360009049+3746025905565260-4657518245567522';
		expect(() => parseAndVerify(beyond, cubes)).toThrow(/at most 7 digits/);
		const other = '(3,3;N) 42=-80538738812075974+80435758145817515+12602123297335631';
		expect(parseAndVerify(other, cubes).equation).toContain('= 42');
	});
});
