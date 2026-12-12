import { error } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { sectionSource } from '$lib/heading-ids';
import { titleText } from '$lib/markdown';
import { loadRevision, requireVisiblePost } from '$lib/server/research';

// The page as Markdown, with formulas in LaTeX, for copying or saving:
//   …/source.md              the whole page (title, text, sources, further reading)
//   …/source.md?section=id   one section of the text
//   …/source.md?download=1   the same as a file download
// Links within the site are made absolute, and the text ends with where it
// came from, so that a copy stays attributable.
const SITE = 'https://powersums.jorisperrenet.com';

export const GET: RequestHandler = async (event) => {
	const { params, url } = event;
	const { db, post } = await requireVisiblePost(event, params.slug);
	const revision = post.current_revision_id
		? await loadRevision(db, post.current_revision_id)
		: null;
	if (!revision) error(404, 'Page not found');

	const address = `${SITE}/research/${post.slug}/`;
	const section = url.searchParams.get('section');
	let text: string;
	if (section) {
		const part = sectionSource(revision.body, section);
		if (part === null) error(404, 'Section not found');
		text = `${part}\n\n---\nFrom “${titleText(revision.title)}”, ${address}#${section}`;
	} else {
		text = [
			`# ${revision.title}`,
			revision.body.trim(),
			revision.sources.trim() ? `## Sources and credits\n\n${revision.sources.trim()}` : '',
			revision.further.trim() ? `## Further reading\n\n${revision.further.trim()}` : '',
			`---\nSource: ${address} (version of ${revision.created_at} UTC). Equal Sums of Like Powers.`
		]
			.filter(Boolean)
			.join('\n\n');
	}
	// Site-relative links would be dead outside the site.
	text = `${text.replace(/\]\(\/(?!\/)/g, `](${SITE}/`)}\n`;

	return new Response(text, {
		headers: {
			'content-type': 'text/markdown; charset=utf-8',
			'content-disposition': `${url.searchParams.has('download') ? 'attachment' : 'inline'}; filename="${post.slug}.md"`,
			'x-content-type-options': 'nosniff',
			'x-robots-tag': 'noindex',
			'cache-control': 'private, max-age=0'
		}
	});
};
