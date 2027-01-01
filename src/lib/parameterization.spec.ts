import { describe, expect, it } from 'vitest';
import {
	checkExample,
	lightTitleHtml,
	parsePowers,
	parseSigned,
	readPowers,
	readShape,
	readShapes,
	shapeHtml,
	shapeLabel,
	shapeTex,
	shapesAsText,
	storePowers
} from './parameterization';

describe('shape labels', () => {
	it('writes one power like a category', () => {
		expect(shapeLabel({ powers: [5], left: 1, right: 5 })).toBe('(5, 1, 5)');
		expect(shapeTex({ powers: [5], left: 1, right: 5 })).toBe('(5,\\,1,\\,5)');
	});

	it('writes several powers in the place of the one power', () => {
		const shape = { powers: [1, 2, 4], left: 3, right: 3 };
		expect(shapeLabel(shape)).toBe('((k=1,2,4), 3, 3)');
		expect(shapeHtml(shape)).toContain('(<i>k</i> = 1, 2, 4), 3, 3');
	});
});

describe('the example of a shape', () => {
	it('reads powers in any order, once each', () => {
		expect(readPowers('6, 2 4 2')).toEqual({ powers: [2, 4, 6], signed: [] });
		expect(typeof readPowers('1')).toBe('string');
		expect(typeof readPowers('2, 21')).toBe('string');
	});

	it('accepts a solution that holds for every power', () => {
		expect(checkExample([2, 4, 6], [2n, 16n, 21n, 25n], [5n, 14n, 23n, 24n])).toBeNull();
	});

	it('refuses a wrong solution and a term on both sides', () => {
		expect(checkExample([5], [107n], [7n, 43n, 57n, 80n, 101n])).toContain('power 5');
		expect(checkExample([2], [5n, 3n], [5n, 3n])).toContain('both sides');
	});

	it('puts the shorter side on the left', () => {
		const shape = readShape('5', '7, 43, 57, 80, 100', '107');
		expect(shape).toMatchObject({ powers: [5], left: 1, right: 5, exampleLeft: ['107'] });
	});
});

describe('a power that holds only with signs', () => {
	// 405^6 + 307^6 + 140^6 = 372^6 + 371^6 + 43^6, and -405 + 140 + 307 = -372 + 43 + 371.
	const left = [405n, 307n, 140n];
	const right = [372n, 371n, 43n];

	it('is written with ± in every form of the label', () => {
		const shape = { powers: [1, 2, 4, 6], signed: [1], left: 4, right: 4 };
		expect(shapeLabel(shape)).toBe('((k=2,4,6; ±1), 4, 4)');
		expect(shapeTex(shape)).toBe('((k=2,4,6;\\,\\pm 1),\\,4,\\,4)');
		expect(shapeHtml(shape)).toContain('(<i>k</i> = 2, 4, 6; ±1), 4, 4');
		expect(lightTitleHtml(`Family $${shapeTex(shape)}$`)).toContain('<i>k</i> = 2, 4, 6; ±1');
		const two = { powers: [1, 2, 3, 4, 6], signed: [1, 3], left: 5, right: 5 };
		expect(shapeLabel(two)).toBe('((k=2,4,6; ±1,3), 5, 5)');
		expect(lightTitleHtml(`Family $${shapeTex(two)}$`)).toContain('<i>k</i> = 2, 4, 6; ±1, 3');
		expect(shapeLabel({ ...shape, signed: [] })).toBe('((k=1,2,4,6), 4, 4)');
	});

	it('is stored with an s and read back', () => {
		expect(storePowers([1, 6], [1])).toBe(',1s,6,');
		expect(parsePowers(',1s,6,')).toEqual([1, 6]);
		expect(parseSigned(',1s,6,')).toEqual([1]);
		expect(parseSigned(',1,6,')).toEqual([]);
	});

	it('is read after one ±, and only where signs are free', () => {
		for (const text of ['6; ±1', '6 +-1', '6, 1s', '6; +/- 1'])
			expect(readPowers(text)).toEqual({ powers: [1, 6], signed: [1] });
		expect(readPowers('2, 4, 6; ±1, 3')).toEqual({ powers: [1, 2, 3, 4, 6], signed: [1, 3] });
		// Everything after the ± is signed: the old "±1, 2, 4, 6" is refused.
		expect(typeof readPowers('±1, 2, 4, 6')).toBe('string');
		expect(typeof readPowers('6; ±2')).toBe('string');
		expect(typeof readPowers('3, 6; ±1')).toBe('string');
	});

	it('is checked with signs, and refused where the power holds as written', () => {
		expect(checkExample([1, 6], left, right, [1])).toBeNull();
		expect(checkExample([1, 6], left, right)).toContain('power 1');
		expect(checkExample([3, 6], left, right, [3])).toContain('No choice of signs');
		expect(checkExample([1, 2], [1n, 6n, 8n], [2n, 4n, 9n], [1])).toContain('without ±');
		// Chen Shuwen: one choice of signs serves k = 1 and 3 together.
		const chen = [
			[21n, 16n, 15n, 8n, 2n],
			[20n, 19n, 12n, 7n, 6n]
		];
		expect(checkExample([1, 2, 3, 4, 6], chen[0], chen[1], [1, 3])).toBeNull();
	});

	it('survives the text an editor types', () => {
		const shapes = readShapes('6; ±1 | 405, 307, 140 | 372, 371, 43');
		expect(Array.isArray(shapes)).toBe(true);
		if (!Array.isArray(shapes)) return;
		expect(shapes[0].signed).toEqual([1]);
		expect(shapesAsText(shapes)).toContain('6; ±1 |');
	});
});

describe('the shapes an editor types', () => {
	const text = [
		'5 | 107 | 7, 43, 57, 80, 100',
		'',
		'5 | 12, 38 | 5, 13, 25, 37',
		'For $0<(a/b)^5<25$ one term is negative.',
		'$$x=y$$'
	].join('\n');

	it('reads blocks with the text of a shape under its first line', () => {
		const shapes = readShapes(text);
		expect(Array.isArray(shapes)).toBe(true);
		if (!Array.isArray(shapes)) return;
		expect(shapes.map((shape) => [shape.left, shape.right])).toEqual([
			[1, 5],
			[2, 4]
		]);
		expect(shapes[0].note).toBe('');
		expect(shapes[1].note).toBe('For $0<(a/b)^5<25$ one term is negative.\n$$x=y$$');
	});

	it('writes them back as the same text', () => {
		const shapes = readShapes(text);
		if (!Array.isArray(shapes)) throw new Error(shapes);
		expect(readShapes(shapesAsText(shapes))).toEqual(shapes);
	});

	it('names the shape that is wrong', () => {
		expect(readShapes('5 | 107 | 7, 43, 57, 80, 101')).toContain('Shape 1');
		expect(readShapes('5 | 107')).toContain('Shape 1');
		expect(readShapes(`${text}\n\n5 | 12, 38 | 5, 13, 25, 37`)).toContain('listed twice');
	});
});

describe('shapes reached at finitely many parameter values', () => {
	it('reads and writes the mark', () => {
		const text = '1, 2, 4, 6, 8 | 3, 4, 19, 27, 34, 35 | 1, 7, 17, 30, 31, 36 | finite';
		const shapes = readShapes(text);
		if (typeof shapes === 'string') throw new Error(shapes);
		expect(shapes[0].finite).toBe(true);
		expect(shapesAsText(shapes)).toBe(text);
		const plain = readShapes('5 | 107 | 7, 43, 57, 80, 100');
		if (typeof plain === 'string') throw new Error(plain);
		expect(plain[0].finite).toBeUndefined();
		expect(readShapes('5 | 107 | 7, 43, 57, 80, 100 | often')).toContain('Shape 1');
	});
});
