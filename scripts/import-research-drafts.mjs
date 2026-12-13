// Load research pages written as Markdown files into the site: new pages, or
// corrections to existing ones in bulk.
//
//   npm run research:import -- <folder> --author "Name" [--kind note|news|problem]
//                              [--comment "What changed"] [--publish] [--remote]
//
// Each .md file has a front matter block (title, slug, optional categories and,
// for problems, asked_by), then the body, then optional "===SOURCES===" and
// "===FURTHER===" sections.
//
// - A page that does not exist yet is created as a draft (published with --publish).
// - A page that exists keeps its state and gets a new revision, visible in its
//   history like any edit. A file identical to the page's current text changes nothing.
// - Categories are replaced only when the front matter has a "categories" line.
//
// Without --remote the local database is used.
import { readFileSync, readdirSync, writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const args = process.argv.slice(2);
const flags = new Set(['--publish', '--remote']);
const valued = new Set(['--author', '--kind', '--comment']);
let folder;
const options = {};
for (let index = 0; index < args.length; index += 1) {
	const argument = args[index];
	if (valued.has(argument)) options[argument.slice(2)] = args[(index += 1)];
	else if (!flags.has(argument) && !folder) folder = argument;
}
const remote = args.includes('--remote');
const publish = args.includes('--publish');
const { author, kind = 'note', comment = 'Imported from Markdown' } = options;
if (!folder || !author || !['note', 'news', 'problem'].includes(kind)) {
	console.log(
		'Usage: npm run research:import -- <folder> --author "Name" [--kind note|news|problem] [--comment "…"] [--publish] [--remote]'
	);
	process.exit(1);
}

// D1 refuses statements of 100 KB or more, so a long text is stored in pieces:
// the revision is inserted with the first piece and the rest is appended.
const PIECE = 25_000;
const BODY_LIMIT = 200_000;
const quote = (text) => `'${String(text).replaceAll("'", "''")}'`;
const statements = [];
const loaded = [];
for (const name of readdirSync(folder)
	.filter((file) => file.endsWith('.md'))
	.sort()) {
	const text = readFileSync(join(folder, name), 'utf8').replace(/\r\n/g, '\n');
	const match = text.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
	if (!match) {
		console.error(`Skipped ${name}: no front matter.`);
		continue;
	}
	const meta = Object.fromEntries(
		match[1].split('\n').map((line) => {
			const at = line.indexOf(':');
			return [line.slice(0, at).trim(), line.slice(at + 1).trim()];
		})
	);
	const [bodyPart, afterSources = ''] = match[2].split(/\n===SOURCES===\n/);
	const [sources, further = ''] = afterSources.split(/\n===FURTHER===\n/);
	const slug = meta.slug;
	if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(slug ?? '') || !meta.title) {
		console.error(`Skipped ${name}: bad title or slug.`);
		continue;
	}
	const body = bodyPart.trim();
	const post = `(SELECT id FROM posts WHERE slug = ${quote(slug)})`;
	const newest = `(SELECT MAX(id) FROM post_revisions WHERE post_id = ${post})`;
	if (body.length > BODY_LIMIT || sources.length > PIECE || further.length > PIECE) {
		console.error(`Skipped ${name}: longer than the site allows.`);
		continue;
	}
	const pieces = [];
	for (let at = 0; at < body.length; at += PIECE) pieces.push(body.slice(at, at + PIECE));
	const revision = `INSERT INTO post_revisions (post_id, editor_id, author_name, title, body, sources, further, comment)
		 SELECT id, NULL, ${quote(author.slice(0, 80))}, ${quote(meta.title)}, ${quote(pieces[0] ?? '')}, ${quote(sources.trim())}, ${quote(further.trim())}, ${quote(comment.slice(0, 300))} FROM posts WHERE slug = ${quote(slug)};`;
	const appended = pieces
		.slice(1)
		.map(
			(piece) => `UPDATE post_revisions SET body = body || ${quote(piece)} WHERE id = ${newest};`
		);
	statements.push(
		`INSERT OR IGNORE INTO posts (slug, kind, state, problem_status, submitted_by, published_at)
		 VALUES (${quote(slug)}, ${quote(kind)}, ${publish ? "'published'" : "'draft'"}, ${kind === 'problem' ? "'open'" : 'NULL'}, ${meta.asked_by ? quote(meta.asked_by.slice(0, 80)) : 'NULL'}, ${publish ? 'CURRENT_TIMESTAMP' : 'NULL'});`,
		revision,
		...appended,
		// Unchanged text: drop the revision just added, so the history stays meaningful.
		`DELETE FROM post_revisions WHERE id = ${newest} AND EXISTS (
		   SELECT 1 FROM posts p JOIN post_revisions c ON c.id = p.current_revision_id
		   WHERE p.slug = ${quote(slug)} AND c.id <> post_revisions.id AND c.title = post_revisions.title
		     AND c.body = post_revisions.body AND c.sources = post_revisions.sources AND c.further = post_revisions.further);`,
		`UPDATE posts SET current_revision_id = ${newest} WHERE slug = ${quote(slug)};`
	);
	if (meta.categories !== undefined) {
		statements.push(`DELETE FROM post_categories WHERE post_id = ${post};`);
		for (const category of meta.categories.split(/\s+/).filter(Boolean)) {
			statements.push(
				`INSERT OR IGNORE INTO post_categories (post_id, category_id) SELECT p.id, c.id FROM posts p, categories c WHERE p.slug = ${quote(slug)} AND c.id = ${quote(category)};`
			);
		}
	}
	loaded.push(`${slug} (${body.length.toLocaleString('en')} characters)`);
}
if (!loaded.length) {
	console.error('Nothing to import.');
	process.exit(1);
}

const directory = mkdtempSync(join(tmpdir(), 'research-drafts-'));
const file = join(directory, 'import.sql');
writeFileSync(file, statements.join('\n'));
const result = spawnSync(
	'npx',
	['wrangler', 'd1', 'execute', 'manifold', remote ? '--remote' : '--local', '--file', file],
	{ encoding: 'utf8' }
);
rmSync(directory, { recursive: true, force: true });
if (result.status !== 0) {
	console.error(result.stderr || result.stdout);
	process.exit(1);
}
console.log(
	`Imported into the ${remote ? 'production' : 'local'} database:\n  ${loaded.join('\n  ')}`
);

// Typeset the new versions now, so that no visitor has to wait for it.
const rendered = spawnSync(
	'node',
	['scripts/render-research.mjs', ...(remote ? ['--remote'] : [])],
	{
		encoding: 'utf8',
		maxBuffer: 1 << 30
	}
);
console.log((rendered.stdout || rendered.stderr).trim());
