import MarkdownIt from 'markdown-it';
import type StateInline from 'markdown-it/lib/rules_inline/state_inline.mjs';
import type StateBlock from 'markdown-it/lib/rules_block/state_block.mjs';
import type StateCore from 'markdown-it/lib/rules_core/state_core.mjs';
import type Token from 'markdown-it/lib/token.mjs';
import katex from 'katex';
import { slugify } from './heading-ids';
import { layoutIdentity } from './identity-layout';

// NOTE: rendered pages are stored (migration 0051). After any change to the
// output of this file, raise RENDER_VERSION in render-core.ts.
//
// Markdown for research posts. Raw HTML is disabled, so the output contains
// only what markdown-it and KaTeX generate; link targets are limited to
// http(s), mailto and in-page anchors by markdown-it's validateLink.

function renderMath(source: string, displayMode: boolean): string {
	try {
		// A displayed identity of a parameterization is laid out in one grid format.
		const tex = displayMode ? layoutIdentity(source) : source;
		return katex.renderToString(tex, { displayMode, throwOnError: false, strict: 'ignore' });
	} catch {
		return `<code>${source.replace(/[&<>]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' })[c]!)}</code>`;
	}
}

// Inline $...$: the opening $ must not be followed by a space, the closing $
// not preceded by one, and a digit may not follow it (so "$5 and $6" is text).
function mathInline(state: StateInline, silent: boolean): boolean {
	const { src, pos } = state;
	if (src.charCodeAt(pos) !== 0x24 || src.charCodeAt(pos + 1) === 0x24) return false;
	if (pos + 1 >= state.posMax || /\s/.test(src[pos + 1])) return false;
	let end = pos + 1;
	while ((end = src.indexOf('$', end)) !== -1) {
		if (src[end - 1] !== '\\') break;
		end += 1;
	}
	if (end === -1 || end >= state.posMax + 1) return false;
	if (/\s/.test(src[end - 1]) || /\d/.test(src[end + 1] ?? '')) return false;
	if (!silent) {
		const token = state.push('math_inline', 'math', 0);
		token.content = src.slice(pos + 1, end);
	}
	state.pos = end + 1;
	return true;
}

// Block $$ ... $$ on its own lines (or opening and closing on one line).
function mathBlock(state: StateBlock, start: number, end: number, silent: boolean): boolean {
	let pos = state.bMarks[start] + state.tShift[start];
	let max = state.eMarks[start];
	if (state.src.slice(pos, pos + 2) !== '$$') return false;
	if (silent) return true;
	let first = state.src.slice(pos + 2, max);
	let last = '';
	let next = start;
	let found = false;
	if (first.trim().endsWith('$$')) {
		first = first.trim().slice(0, -2);
		found = true;
	}
	while (!found) {
		next += 1;
		if (next >= end) break;
		pos = state.bMarks[next] + state.tShift[next];
		max = state.eMarks[next];
		const line = state.src.slice(pos, max);
		if (line.trim().endsWith('$$')) {
			last = line.slice(0, line.lastIndexOf('$$'));
			found = true;
		}
	}
	state.line = next + 1;
	const token = state.push('math_block', 'math', 0);
	token.block = true;
	token.content =
		(first.trim() ? `${first}\n` : '') +
		state.getLines(start + 1, next, state.tShift[start], true) +
		(last.trim() ? last : '');
	token.map = [start, state.line];
	return true;
}

// Hover note: [shown text]{explanation}. The explanation appears when the text
// is pointed at or focused. Used for dates whose sources disagree, for example
// [1988]{published 1988; found 1986–87 according to secondary sources}.
function hoverNote(state: StateInline, silent: boolean): boolean {
	const { src, pos } = state;
	if (src.charCodeAt(pos) !== 0x5b) return false;
	const close = src.indexOf(']', pos + 1);
	if (close === -1 || close >= state.posMax || src[close + 1] !== '{') return false;
	const end = src.indexOf('}', close + 2);
	if (end === -1 || end >= state.posMax) return false;
	const text = src.slice(pos + 1, close);
	const note = src.slice(close + 2, end);
	if (!text.trim() || !note.trim() || text.length > 80 || note.length > 500) return false;
	if (/[[\]\n$]/.test(text) || /[{\n]/.test(note)) return false;
	if (!silent) {
		const token = state.push('hover_note', 'span', 0);
		token.content = text;
		token.meta = { note };
	}
	state.pos = end + 1;
	return true;
}

// `html` is the heading rendered inline (formulas included), for tables of contents.
export type Heading = { level: number; text: string; html: string; id: string };

// Plain text gets two automatic touches, unless it already sits inside a link:
// OEIS sequence numbers (A261572) become links to the sequence, and categories
// written without dollar signs, such as (6,1,6), are typeset as formulas (and
// so linked to the archive like $(6,1,6)$).
const AUTO = /\bA\d{6}\b|\(\d{1,2},\s?\d{1,2},\s?\d{1,2}\)/g;

function autoLinks(state: StateCore): void {
	for (const block of state.tokens) {
		if (block.type !== 'inline' || !block.children) continue;
		const children: Token[] = [];
		let linkDepth = 0;
		for (const child of block.children) {
			if (child.type === 'link_open') linkDepth += 1;
			if (child.type === 'link_close') linkDepth -= 1;
			// A formula inside a link must not become a link itself.
			if (child.type === 'math_inline' && linkDepth > 0) child.meta = { inLink: true };
			const matches = child.type === 'text' ? [...child.content.matchAll(AUTO)] : [];
			// Inside a link a category is still typeset, but an OEIS number is left alone.
			const usable = matches.filter((match) => linkDepth === 0 || match[0][0] === '(');
			if (!usable.length) {
				children.push(child);
				continue;
			}
			const text = (content: string) => {
				const token = new state.Token('text', '', 0);
				token.content = content;
				return token;
			};
			let last = 0;
			for (const match of usable) {
				if (match.index > last) children.push(text(child.content.slice(last, match.index)));
				if (match[0][0] === '(') {
					const math = new state.Token('math_inline', 'math', 0);
					math.content = match[0].replace(/\s/g, '');
					math.meta = { inLink: linkDepth > 0 };
					children.push(math);
				} else {
					const open = new state.Token('link_open', 'a', 1);
					open.attrSet('href', `https://oeis.org/${match[0]}`);
					children.push(open, text(match[0]), new state.Token('link_close', 'a', -1));
				}
				last = match.index + match[0].length;
			}
			if (last < child.content.length) children.push(text(child.content.slice(last)));
		}
		block.children = children;
	}
}

// Tables: a column whose cells are all short (a date, a name, a number, a
// case) never wraps, so it cannot be squeezed to a few letters per line by a
// wide neighbour; columns with longer text wrap at spaces as usual. A table
// too wide for the page scrolls sideways inside its own box.
const SHORT_CELL = 24;

function cellLength(content: string): number {
	return content
		.replace(/\[([^\]]*)\]\([^)]*\)/g, '$1')
		.replace(/\[([^\]]*)\]\{[^}]*\}/g, '$1')
		.replace(/\\[a-zA-Z]+/g, 'x')
		.replace(/[$*_`{}\\^]/g, '').length;
}

function tableColumns(state: StateCore): void {
	const tokens = state.tokens;
	for (let start = 0; start < tokens.length; start += 1) {
		if (tokens[start].type !== 'table_open') continue;
		const cells: Token[][] = [];
		const longest: number[] = [];
		let column = 0;
		let index = start + 1;
		for (; index < tokens.length && tokens[index].type !== 'table_close'; index += 1) {
			const token = tokens[index];
			if (token.type === 'tr_open') column = 0;
			if (token.type !== 'th_open' && token.type !== 'td_open') continue;
			(cells[column] ??= []).push(token);
			longest[column] = Math.max(longest[column] ?? 0, cellLength(tokens[index + 1].content));
			column += 1;
		}
		cells.forEach((columnCells, at) => {
			if (longest[at] > SHORT_CELL) return;
			for (const cell of columnCells) cell.attrJoin('class', 'nowrap');
		});
		start = index;
	}
}

// Maps "k,m,n" to the path of that category's page.
export type CategoryPaths = Record<string, string>;

// What the text being rendered needs: where its headings are collected, the
// paths of the categories, and the heading ids already given out.
let current: { headings: Heading[]; categoryPaths?: CategoryPaths; used: Map<string, number> } = {
	headings: [],
	used: new Map()
};
let shared: MarkdownIt | undefined;

// The renderer is built once and used for every text. Building one compiles
// the patterns that recognise links, which took more processor time than
// rendering a short text did, and a page renders dozens of them. Rendering is
// synchronous, so one text is rendered at a time.
function createRenderer(headings: Heading[], categoryPaths?: CategoryPaths) {
	current = { headings, categoryPaths, used: new Map() };
	return (shared ??= buildRenderer());
}

function buildRenderer() {
	const md = new MarkdownIt({ html: false, linkify: true, typographer: false });
	// No remote images: they would let a post track its readers.
	md.disable('image');
	md.inline.ruler.after('escape', 'math_inline', mathInline);
	md.block.ruler.after('blockquote', 'math_block', mathBlock, {
		alt: ['paragraph', 'reference', 'blockquote', 'list']
	});
	md.inline.ruler.before('link', 'hover_note', hoverNote);
	md.core.ruler.push('auto_links', autoLinks);
	md.core.ruler.push('table_columns', tableColumns);
	md.renderer.rules.table_open = () => '<div class="table-scroll"><table>\n';
	md.renderer.rules.table_close = () => '</table></div>\n';
	md.renderer.rules.hover_note = (tokens, index) => {
		const text = md.utils.escapeHtml(tokens[index].content);
		const note = md.utils.escapeHtml(String(tokens[index].meta.note));
		return `<span class="hover-note" role="button" tabindex="0" data-note="${note}">${text}</span>`;
	};
	// A formula that is exactly a category, such as $(6,3,4)$, links to that
	// category's page in the archive when the caller supplies the paths.
	md.renderer.rules.math_inline = (tokens, index, _options, env) => {
		const content = tokens[index].content;
		const rendered = renderMath(content, false);
		const category = content.match(/^\((\d+),\s*(\d+),\s*(\d+)\)$/);
		const path =
			category && current.categoryPaths?.[`${category[1]},${category[2]},${category[3]}`];
		if (!path || env?.plainMath || tokens[index].meta?.inLink) return rendered;
		return `<a class="category-link" href="${md.utils.escapeHtml(path)}">${rendered}</a>`;
	};
	md.renderer.rules.math_block = (tokens, index) =>
		`<div class="math-block">${renderMath(tokens[index].content, true)}</div>\n`;

	// External links open in a new tab and carry no referrer or ranking.
	const defaultLinkOpen =
		md.renderer.rules.link_open ??
		((tokens, index, options, _env, self) => self.renderToken(tokens, index, options));
	md.renderer.rules.link_open = (tokens, index, options, env, self) => {
		const href = tokens[index].attrGet('href') ?? '';
		if (/^https?:\/\//i.test(href)) {
			tokens[index].attrSet('target', '_blank');
			tokens[index].attrSet('rel', 'noreferrer nofollow');
		}
		return defaultLinkOpen(tokens, index, options, env, self);
	};

	// Headings get stable ids for the table of contents; h1 is reserved for the title.
	md.renderer.rules.heading_open = (tokens, index, options, env, self) => {
		const token = tokens[index];
		const level = Math.min(Number(token.tag.slice(1)) + 1, 6);
		token.tag = `h${level}`;
		tokens[index + 2].tag = `h${level}`;
		// A heading stays a heading: its formulas are not links to the archive.
		for (const child of tokens[index + 1].children ?? []) {
			if (child.type === 'math_inline') child.meta = { inLink: true };
		}
		const text = tokens[index + 1].content;
		const base = slugify(text) || 'section';
		const count = current.used.get(base) ?? 0;
		current.used.set(base, count + 1);
		const id = count ? `${base}-${count + 1}` : base;
		token.attrSet('id', id);
		// The table of contents wraps this in its own link, so no links inside.
		const html = self.renderInline(tokens[index + 1].children ?? [], options, {
			...env,
			plainMath: true
		});
		current.headings.push({ level, text, html, id });
		token.meta = { id };
		return self.renderToken(tokens, index, options);
	};
	// Each heading ends with a link to itself, so that a section can be shared.
	md.renderer.rules.heading_close = (tokens, index, options, _env, self) => {
		const id = tokens[index - 2]?.meta?.id;
		const safe = md.utils.escapeHtml(String(id));
		// After the link, a button that copies the section's Markdown (see copy-buttons.ts).
		const anchor = id
			? ` <a class="heading-anchor" href="#${safe}" aria-label="Link to this section" title="Link to this section">§</a>` +
				`<button type="button" class="heading-copy" data-section="${safe}" aria-label="Copy this section as Markdown" title="Copy this section as Markdown">copy</button>`
			: '';
		return `${anchor}${self.renderToken(tokens, index, options)}`;
	};
	return md;
}

export function renderMarkdown(
	source: string,
	categoryPaths?: CategoryPaths
): { html: string; headings: Heading[] } {
	const headings: Heading[] = [];
	const html = createRenderer(headings, categoryPaths).render(source ?? '');
	return { html, headings };
}

// A short teaser for lists of posts: the first paragraph of prose, cut at a
// word boundary outside any formula, rendered inline (formulas included).
function excerptSource(source: string, limit: number): string {
	// Join the leading prose paragraphs; a simple displayed formula between
	// them is shown inline. Headings, tables, lists, quotes and code are skipped.
	const parts: string[] = [];
	let length = 0;
	const blocks = (source ?? '').replace(/```[\s\S]*?(```|$)/g, '').split(/\n\s*\n/);
	for (const raw of blocks) {
		const block = raw.trim();
		if (!block || /^(#|\||[-*+] |\d+\. |>)/.test(block)) continue;
		const display = block.match(/^\$\$([\s\S]*?)\$\$[.,;]?$/);
		if (display && /\\begin|\\\\|\\tag/.test(display[1])) break;
		// Inline, the wide gaps of a displayed formula (\quad, \qquad) become thin ones.
		const part = display
			? `$${display[1]
					.replace(/\\q?quad\b/g, '\\;')
					.replace(/\s+/g, ' ')
					.trim()}$`
			: block;
		parts.push(part);
		length += part.length;
		if (length >= limit) break;
	}
	let text = parts.join(' ').replace(/\s+/g, ' ');
	if (text.length > limit) {
		let cut = text.lastIndexOf(' ', limit);
		if (cut < limit / 2) cut = limit;
		// Do not stop inside $…$: back up to before the unclosed formula.
		const dollars = text.slice(0, cut).match(/(?<!\\)\$/g)?.length ?? 0;
		if (dollars % 2 === 1) cut = text.lastIndexOf('$', cut - 1);
		text = `${text.slice(0, cut).trimEnd()} …`;
	}
	return text;
}

export function renderExcerpt(source: string, limit = 260): string {
	return createRenderer([]).renderInline(excerptSource(source, limit));
}

// The same teaser as plain text, for meta descriptions and structured data.
export function plainExcerpt(source: string, limit = 180): string {
	return titleText(
		excerptSource(source, limit)
			.replace(/\[([^\]]+)\]\((?:[^)]+)\)/g, '$1')
			.replace(/\[([^\]]+)\]\{[^}]*\}/g, '$1')
			.replace(/(\*\*|__|`)/g, '')
	);
}

// Titles may contain $…$ formulas. `renderTitle` gives the HTML for headings
// and link texts (no links inside); `titleText` gives plain text for the
// browser title, sorting and search engines.
export function renderTitle(title: string): string {
	return createRenderer([]).renderInline(title ?? '', { plainMath: true });
}

const SUPERSCRIPTS: Record<string, string> = {
	'0': '⁰',
	'1': '¹',
	'2': '²',
	'3': '³',
	'4': '⁴',
	'5': '⁵',
	'6': '⁶',
	'7': '⁷',
	'8': '⁸',
	'9': '⁹'
};

const SUBSCRIPTS = '₀₁₂₃₄₅₆₇₈₉';
const SYMBOLS: Record<string, string> = {
	ne: '≠',
	le: '≤',
	ge: '≥',
	dots: '…',
	cdots: '…',
	ldots: '…',
	cdot: '·',
	times: '×',
	pm: '±',
	mid: '|',
	equiv: '≡',
	to: '→'
};

export function titleText(title: string): string {
	return (
		(title ?? '')
			.replace(/\$/g, '')
			.replace(/\^\{?(\d+)\}?/g, (_match, digits: string) =>
				[...digits].map((digit) => SUPERSCRIPTS[digit]).join('')
			)
			.replace(/_\{?(\d+)\}?/g, (_match, digits: string) =>
				[...digits].map((digit) => SUBSCRIPTS[Number(digit)]).join('')
			)
			// ±1, not ± 1, for the powers that hold with signs.
			.replace(/\\pm\s+(?=\d)/g, '±')
			.replace(
				/\\(ne|le|ge|dots|cdots|ldots|cdot|times|pm|mid|equiv|to)\b/g,
				(_match, name: string) => SYMBOLS[name]
			)
			.replace(/\\pmod\s*\{?(\d+)\}?/g, '(mod $1)')
			.replace(/\\(?:,|;|!| )/g, ' ')
			.replace(/\\[a-zA-Z]+/g, '')
			.replace(/[{}]/g, '')
			.replace(/\s+/g, ' ')
			.trim()
	);
}
