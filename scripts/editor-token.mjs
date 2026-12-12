// Manage research editors.
//
//   node scripts/editor-token.mjs create "Name" [--remote]
//   node scripts/editor-token.mjs revoke "Name" [--remote]
//   node scripts/editor-token.mjs list [--remote]
//
// `create` prints the access token once; only its SHA-256 hash is stored, so
// it cannot be shown again. Without --remote the local database is used.
import { createHash, randomBytes } from 'node:crypto';
import { spawnSync } from 'node:child_process';

const [command, ...rest] = process.argv.slice(2);
const remote = rest.includes('--remote');
const name = rest.find((argument) => !argument.startsWith('--'));

function run(sql) {
	const result = spawnSync(
		'npx',
		[
			'wrangler',
			'd1',
			'execute',
			'manifold',
			remote ? '--remote' : '--local',
			'--json',
			'--command',
			sql
		],
		{ encoding: 'utf8' }
	);
	if (result.status !== 0) {
		console.error(result.stderr || result.stdout);
		process.exit(1);
	}
	return JSON.parse(result.stdout)[0].results;
}

const quote = (text) => `'${text.replaceAll("'", "''")}'`;

if (command === 'create' && name) {
	const token = randomBytes(32).toString('base64url');
	const hash = createHash('sha256').update(token).digest('hex');
	run(`INSERT INTO editors (name, token_hash) VALUES (${quote(name)}, '${hash}')`);
	console.log(`Editor "${name}" created (${remote ? 'production' : 'local'}).`);
	console.log(`Access token (shown once, send it privately):\n\n  ${token}\n`);
} else if (command === 'revoke' && name) {
	run(
		`UPDATE editors SET revoked_at = CURRENT_TIMESTAMP WHERE name = ${quote(name)} AND revoked_at IS NULL`
	);
	console.log(`Editor "${name}" revoked (${remote ? 'production' : 'local'}).`);
} else if (command === 'list') {
	console.table(run('SELECT id, name, role, created_at, revoked_at FROM editors ORDER BY id'));
} else {
	console.log(
		'Usage: node scripts/editor-token.mjs create|revoke "Name" [--remote]  |  list [--remote]'
	);
	process.exit(1);
}
