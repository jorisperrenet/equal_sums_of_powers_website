import { describe, expect, it } from 'vitest';
import { sectionSource, sourceHeadings } from './heading-ids';
import { renderMarkdown } from './markdown';

const source = [
	'# One $x^4$',
	'intro',
	'## Part',
	'detail',
	'```',
	'# not a heading',
	'```',
	'# One $x^4$',
	'second'
].join('\n');

describe('heading ids of the Markdown source', () => {
	it('are the ids the renderer puts on the headings', () => {
		expect(sourceHeadings(source).map((heading) => heading.id)).toEqual(
			renderMarkdown(source).headings.map((heading) => heading.id)
		);
	});

	it('cut out one section, up to the next heading of the same level', () => {
		expect(sectionSource(source, 'one-x-4')).toBe(
			'# One $x^4$\nintro\n## Part\ndetail\n```\n# not a heading\n```'
		);
		expect(sectionSource(source, 'part')).toBe('## Part\ndetail\n```\n# not a heading\n```');
		expect(sectionSource(source, 'one-x-4-2')).toBe('# One $x^4$\nsecond');
		expect(sectionSource(source, 'missing')).toBeNull();
	});
});
