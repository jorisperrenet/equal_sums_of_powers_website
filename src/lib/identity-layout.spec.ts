import { existsSync, readFileSync } from 'node:fs';
import katex from 'katex';
import { describe, expect, it } from 'vitest';
import { layoutIdentity } from './identity-layout';

const typesets = (tex: string) =>
	katex.renderToString(tex, { displayMode: true, throwOnError: true, strict: 'ignore' });

describe('the layout of an identity', () => {
	const pearson =
		'\\begin{gathered}\\begin{aligned}P&=5b^2-4a^2,\\\\ x_1&=76a^2-200ab+415b^2,\\\\ y_1&=332a^2-200ab+95b^2, & y_2&=-280a^2+408ab+150b^2,\\\\ y_3&=-120a^2-408ab+350b^2, & y_4&=8P,\\\\ y_5&=10P, & y_6&=56P, & y_7&=70P\\end{aligned}\\\\[6pt] x_1^k=\\sum_{i=1}^{7}y_i^k,\\quad k=5\\end{gathered}';

	it('puts the auxiliaries in one grid and the terms of both sides in another', () => {
		const out = layoutIdentity(pearson);
		expect(out).not.toBe(pearson);
		// Two grids: the auxiliaries, then x and y sharing their columns; then the equation.
		expect(out.match(/\\begin\{alignedat\}/g)).toHaveLength(2);
		// The longest term allows two columns, for the y terms as for the one x term.
		expect(out).toContain('\\begin{alignedat}{2}x_1&=76a^2-200ab+415b^2,');
		expect(out.indexOf('P&=')).toBeLessThan(out.indexOf('x_1&='));
		expect(out.indexOf('x_1&=')).toBeLessThan(out.indexOf('y_1&='));
		expect(out.trimEnd().endsWith('x_1^k=\\sum_{i=1}^{7}y_i^k,\\quad k=5\\end{gathered}')).toBe(
			true
		);
		// Seven right terms with one width of column: no term alone at the far right.
		expect(out).toContain('y_7&=70P');
		expect(() => typesets(out)).not.toThrow();
	});

	it('reads the form in which a family is typed', () => {
		const typed =
			'\\begin{aligned}x_1&=a+b, & x_2&=a-b,\\\\ y_1&=2a\\end{aligned}\\qquad x_1^k+x_2^k=y_1^k,\\quad k=1';
		const out = layoutIdentity(typed);
		expect(out).toContain('x_1&=a+b, &\\qquad x_2&=a-b,');
		expect(out).toContain('y_1&=2a\\end{alignedat}');
		expect(() => typesets(out)).not.toThrow();
	});

	it('keeps commas inside braces and nested environments together', () => {
		const nested =
			'\\begin{aligned}x_1&=\\binom{a}{b}+f(a,b), & y_1&=\\begin{cases}a&b\\\\c&d\\end{cases}\\end{aligned}\\qquad x_1^k=y_1^k';
		const out = layoutIdentity(nested);
		expect(out).toContain('\\begin{cases}a&b\\\\c&d\\end{cases}');
		expect(() => typesets(out)).not.toThrow();
	});

	it('leaves other formulas as they are', () => {
		for (const tex of [
			'a^2+b^2=c^2',
			'\\begin{aligned}a&=1\\\\ b&=2\\end{aligned}',
			'\\begin{aligned}x_1&=a, & broken\\end{aligned}\\qquad x_1=y_1'
		])
			expect(layoutIdentity(tex)).toBe(tex);
	});

	// The families kept locally (to-contribute/ is not in the repository): every
	// identity must still typeset after the layout.
	const local = 'to-contribute/parameterizations/texcheck.json';
	it.skipIf(!existsSync(local))('typesets every recorded family', () => {
		const families = JSON.parse(readFileSync(local, 'utf8')) as { id: string; body: string }[];
		let laid = 0;
		const kept: string[] = [];
		for (const family of families) {
			const match = /\*\*Identity\.\*\*\n\n\$\$([\s\S]*?)\$\$/.exec(family.body);
			if (!match) continue;
			const out = layoutIdentity(match[1]);
			if (out === match[1]) kept.push(family.id);
			else laid += 1;
			expect(() => typesets(out), family.id).not.toThrow();
		}
		console.log(`${laid} identities laid out, ${kept.length} left as written: ${kept.join(' ')}`);
		expect(laid).toBeGreaterThan(400);
	});
});
