// Heading ids, shared by the Markdown renderer (which puts them on the
// headings) and the Markdown export (which cuts a section out of the source).

export function slugify(text: string): string {
	return text
		.toLowerCase()
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-+|-+$/g, '')
		.slice(0, 60);
}

export type SourceHeading = { id: string; level: number; line: number; text: string };

// The headings of a Markdown text with the ids the renderer gives them:
// the slug of the heading's text, numbered from the second use of a slug.
export function sourceHeadings(source: string): SourceHeading[] {
	const headings: SourceHeading[] = [];
	const used = new Map<string, number>();
	let fenced = false;
	source.split('\n').forEach((raw, line) => {
		if (/^\s*(```|~~~)/.test(raw)) fenced = !fenced;
		if (fenced) return;
		const match = raw.match(/^(#{1,6})[ \t]+(.*?)[ \t]*#*[ \t]*$/);
		if (!match) return;
		const text = match[2];
		const base = slugify(text) || 'section';
		const count = used.get(base) ?? 0;
		used.set(base, count + 1);
		headings.push({
			id: count ? `${base}-${count + 1}` : base,
			level: match[1].length,
			line,
			text
		});
	});
	return headings;
}

// The Markdown of one section: its heading and everything up to the next
// heading of the same or a higher level. Null when the id is unknown.
export function sectionSource(source: string, id: string): string | null {
	const headings = sourceHeadings(source);
	const at = headings.findIndex((heading) => heading.id === id);
	if (at === -1) return null;
	const next = headings.slice(at + 1).find((heading) => heading.level <= headings[at].level);
	return source
		.split('\n')
		.slice(headings[at].line, next ? next.line : undefined)
		.join('\n')
		.trim();
}
