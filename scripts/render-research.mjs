// Typeset the research pages ahead of time and store the result (migration
// 0051), so that the Worker serves stored HTML and never has to typeset a long
// note during a visit.
//
//   npm run research:render              local database
//   npm run research:render -- --remote  production
//   npm run research:render -- --all     also pages that are already stored
//
// Run it after `npm run research:import` and after a deploy that changes the
// renderer (RENDER_VERSION in src/lib/render-core.ts). Pages it has not seen,
// such as one just edited on the site, are typeset on their first visit.
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { spawnSync } from 'node:child_process';

const remote = process.argv.includes('--remote');
const all = process.argv.includes('--all');
const where = remote ? '--remote' : '--local';
const directory = mkdtempSync(join(tmpdir(), 'research-render-'));

function run(command, args) {
	const result = spawnSync(command, args, { encoding: 'utf8', maxBuffer: 1 << 30 });
	if (result.status !== 0) {
		console.error(result.stderr || result.stdout);
		rmSync(directory, { recursive: true, force: true });
		process.exit(1);
	}
	return result.stdout;
}

function query(sql) {
	const out = run('npx', [
		'wrangler',
		'd1',
		'execute',
		'manifold',
		where,
		'--json',
		'--command',
		sql
	]);
	return JSON.parse(out.slice(out.indexOf('[')))[0].results;
}

// The renderer is TypeScript; bundle it once for Node.
const bundle = join(directory, 'render-core.mjs');
run('npx', [
	'esbuild',
	'src/lib/render-core.ts',
	'--bundle',
	'--platform=node',
	'--format=esm',
	`--outfile=${bundle}`,
	'--log-level=error'
]);
const { RENDER_VERSION, EXCERPT_LENGTH, categoryPathsFrom, renderPage, renderSummary } =
	await import(pathToFileURL(bundle).href);
void EXCERPT_LENGTH;

const paths = categoryPathsFrom(
	query(
		`SELECT id, exponent, left_count, right_count FROM categories
		 WHERE format = 'equality' AND id = exponent || '-' || left_count || '-' || right_count`
	)
);
const pending = query(
	`SELECT r.id FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
	 WHERE ${
			all
				? '1 = 1'
				: `r.render_version IS NOT ${RENDER_VERSION} OR NOT EXISTS (
	   SELECT 1 FROM post_renderings x
	   WHERE x.revision_id = r.id AND x.version = ${RENDER_VERSION} AND x.part = 'meta')`
		}
	 ORDER BY r.id`
).map((row) => row.id);
if (!pending.length) {
	console.log(`Every page is already stored (${remote ? 'production' : 'local'}).`);
	rmSync(directory, { recursive: true, force: true });
	process.exit(0);
}

// D1 refuses statements of 100 KB or more, so the HTML goes in in pieces.
const PIECE = 20_000;
const quote = (text) => `'${String(text).replaceAll("'", "''")}'`;
const statements = [];
let bytes = 0;
// Texts are fetched a few pages at a time to keep each answer small.
for (let at = 0; at < pending.length; at += 8) {
	const ids = pending.slice(at, at + 8).join(',');
	for (const revision of query(
		`SELECT id, post_id, title, body, sources, further FROM post_revisions WHERE id IN (${ids})`
	)) {
		const page = renderPage(revision, paths);
		const summary = renderSummary(revision.title, revision.body.slice(0, 2000));
		// Renderings of earlier versions of the same page are no longer needed.
		statements.push(
			`DELETE FROM post_renderings WHERE revision_id IN (SELECT id FROM post_revisions WHERE post_id = ${revision.post_id});`
		);
		const parts = [
			['html', page.html],
			['sources', page.sourcesHtml],
			['further', page.furtherHtml],
			['meta', JSON.stringify(page.meta)]
		];
		for (const [part, text] of parts) {
			// Stored pieces of up to 400,000 characters, each built from short statements.
			for (let start = 0, seq = 0; start < text.length; start += 400_000, seq += 1) {
				const piece = text.slice(start, start + 400_000);
				statements.push(
					`INSERT INTO post_renderings (revision_id, part, seq, version, chunk) VALUES (${revision.id}, '${part}', ${seq}, ${RENDER_VERSION}, ${quote(piece.slice(0, PIECE))});`
				);
				for (let more = PIECE; more < piece.length; more += PIECE) {
					statements.push(
						`UPDATE post_renderings SET chunk = chunk || ${quote(piece.slice(more, more + PIECE))} WHERE revision_id = ${revision.id} AND part = '${part}' AND seq = ${seq};`
					);
				}
			}
			bytes += text.length;
		}
		statements.push(
			`UPDATE post_revisions SET title_html = ${quote(summary.titleHtml)}, excerpt_html = ${quote(summary.excerptHtml)}, render_version = ${RENDER_VERSION} WHERE id = ${revision.id};`
		);
	}
}

const file = join(directory, 'renderings.sql');
writeFileSync(file, statements.join('\n'));
run('npx', ['wrangler', 'd1', 'execute', 'manifold', where, '--file', file, '--yes']);
rmSync(directory, { recursive: true, force: true });
console.log(
	`Stored ${pending.length} pages (${(bytes / 1e6).toFixed(1)} MB of HTML) in the ${remote ? 'production' : 'local'} database.`
);
