import { describe, expect, it } from 'vitest';
import { renderExcerpt, renderMarkdown } from './markdown';
import { diffLines } from './diff';
import { buildMessage } from './server/notify';

describe('renderMarkdown', () => {
	it('renders inline and displayed formulas with KaTeX', () => {
		const { html } = renderMarkdown('Take $a^4+b^4$ and\n\n$$\nc^4+d^4\n$$\n');
		expect(html.match(/class="katex"/g)?.length).toBe(2);
		expect(html).toContain('math-block');
	});

	it('leaves prices alone', () => {
		expect(renderMarkdown('Costs $5 and $6.').html).not.toContain('katex');
	});

	it('escapes raw HTML and drops script links and images', () => {
		const { html } = renderMarkdown(
			'<script>alert(1)</script> [x](javascript:alert(1)) ![i](https://example.com/a.png)'
		);
		expect(html).not.toContain('<script');
		expect(html).not.toContain('href="javascript:');
		expect(html).not.toContain('<img');
	});

	it('demotes headings below the page title and gives them ids', () => {
		const { html, headings } = renderMarkdown('# One\n\n## Two\n\n# One');
		expect(html).toContain('<h2 id="one">');
		expect(html).toContain('<h3 id="two">');
		expect(headings.map((heading) => heading.id)).toEqual(['one', 'two', 'one-2']);
		expect(renderMarkdown('## Case $k=4$').headings[0].html).toContain('class="katex"');
	});

	it('renders hover notes and leaves links and plain brackets alone', () => {
		const { html } = renderMarkdown(
			'Elkies ([1988]{published 1988; found 1986–87 <b>}) and [a link](https://oeis.org/) and [x] {y}.'
		);
		expect(html).toContain(
			'<span class="hover-note" role="button" tabindex="0" data-note="published 1988; found 1986–87 &lt;b&gt;">1988</span>'
		);
		expect(html).toContain('<a href="https://oeis.org/"');
		expect(html).toContain('[x] {y}');
	});

	it('links OEIS sequence numbers, but not ones already inside a link', () => {
		const { html } = renderMarkdown('See A261572 and [OEIS A132410](https://oeis.org/A132410).');
		expect(html).toContain('<a href="https://oeis.org/A261572" target="_blank"');
		expect(html.match(/oeis\.org\/A132410/g)?.length).toBe(1);
	});

	it('typesets categories written as plain text, also in headings', () => {
		const { html, headings } = renderMarkdown('## (6,1,6)\n\nSee (6, 3, 4) and (493,335,65).', {
			'6,3,4': '/6/3-4/'
		});
		expect(headings[0].html).toContain('class="katex"');
		expect(html).toContain('<a class="category-link" href="/6/3-4/">');
		expect(html).toContain('(493,335,65)');
	});

	it('keeps short table columns on one line and lets tables scroll', () => {
		const { html } = renderMarkdown(
			'| Date | Result |\n|---|---|\n| 1934 | A long description that goes on well past the limit for short cells. |'
		);
		expect(html).toContain('<div class="table-scroll"><table>');
		expect(html).toContain('<th class="nowrap">Date</th>');
		expect(html).toContain('<td class="nowrap">1934</td>');
		expect(html).toContain('<th>Result</th>');
	});

	it('opens external links in a new tab without a referrer', () => {
		expect(renderMarkdown('[OEIS](https://oeis.org/A261572)').html).toContain(
			'target="_blank" rel="noreferrer nofollow"'
		);
	});
});

describe('renderExcerpt', () => {
	it('joins leading prose, skips headings and tables, and renders formulas', () => {
		const html = renderExcerpt(
			'## Heading\n\n| a | b |\n\nThe equation is\n\n$$\na^4+b^4=c^4+d^4\n$$\n\nMore text.'
		);
		expect(html.match(/class="katex"/g)?.length).toBe(1);
		expect(html).not.toContain('Heading');
		expect(html).toContain('The equation is');
		expect(html).toContain('More text.');
	});

	it('never cuts inside a formula', () => {
		const html = renderExcerpt(
			`Start ${'word '.repeat(10)}$x_1^4+x_2^4+x_3^4+x_4^4+x_5^4$ end`,
			70
		);
		expect(html).not.toContain('$');
		expect(html.endsWith('…')).toBe(true);
	});
});

describe('diffLines', () => {
	it('marks added and removed lines', () => {
		expect(diffLines('a\nb\nc', 'a\nc\nd')).toEqual([
			{ type: 'same', text: 'a' },
			{ type: 'removed', text: 'b' },
			{ type: 'same', text: 'c' },
			{ type: 'added', text: 'd' }
		]);
	});
});

describe('buildMessage', () => {
	it('builds a plain-text email with an encoded subject and no header injection', () => {
		const raw = buildMessage(
			'from@example.com',
			'to@example.com',
			'Edited: a⁴\r\nBcc: x@y.z',
			'Body'
		);
		const [head, body] = raw.split('\r\n\r\n');
		expect(head).toContain('To: <to@example.com>');
		expect(head).toMatch(/Subject: =\?UTF-8\?B\?[A-Za-z0-9+/=]+\?=/);
		expect(head).not.toContain('Bcc');
		expect(atob(body)).toBe('Body');
	});
});
