// Writes the database as it is after every migration, in two files that are
// read instead of the migrations:
//
//   database/schema.sql   every table with its indexes and its triggers
//   database/README.md    what each write sets in motion: which triggers fire
//                         on it and which tables they write, followed through
//
// The migrations stay the source of truth. This script replays them into an
// empty SQLite database in memory (node:sqlite, the same engine as D1) and
// describes the result, so the two files cannot say anything the migrations do
// not. Run it after adding a migration:
//
//   npm run db:describe            writes both files
//   npm run db:describe -- --check fails when they are out of date

import { DatabaseSync } from 'node:sqlite';
import { readdirSync, readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const migrationsDirectory = `${root}migrations/`;
const outputDirectory = `${root}database/`;
const check = process.argv.includes('--check');

const files = readdirSync(migrationsDirectory)
	.filter((name) => /^\d{4}_.*\.sql$/.test(name))
	.sort();
// Only the structure matters here. Some migrations add rows that refer to
// rows of production, which an empty database does not have, so foreign keys
// are not enforced during the replay.
const db = new DatabaseSync(':memory:', { enableForeignKeyConstraints: false });
// Which migration last created each trigger, index and table.
const createdIn = new Map();
for (const file of files) {
	const sql = readFileSync(migrationsDirectory + file, 'utf8');
	try {
		// The first migration turns foreign keys on; see above.
		db.exec(sql.replace(/PRAGMA\s+foreign_keys\s*=\s*\w+\s*;/gi, ''));
	} catch (error) {
		console.error(`${file}: ${error.message}`);
		process.exit(1);
	}
	const created = sql.matchAll(
		/CREATE\s+(?:UNIQUE\s+)?(TABLE|INDEX|TRIGGER)\s+(?:IF\s+NOT\s+EXISTS\s+)?["`]?(\w+)/gi
	);
	for (const [, , name] of created) createdIn.set(name, file.slice(0, 4));
}

const objects = db
	.prepare(
		`SELECT type, name, tbl_name AS tableName, sql FROM sqlite_master
		 WHERE name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' AND sql IS NOT NULL
		 ORDER BY tbl_name, CASE type WHEN 'table' THEN 0 WHEN 'index' THEN 1 WHEN 'trigger' THEN 2 ELSE 3 END, name`
	)
	.all();
const tables = objects.filter((object) => object.type === 'table').map((object) => object.name);
const of = (table, type) =>
	objects.filter((object) => object.tableName === table && object.type === type);

// ---------- schema.sql ----------
const schema = [
	'-- The database after every migration. Written by scripts/describe-database.mjs;',
	'-- do not edit. The migrations in migrations/ are the source of truth.',
	`-- Migrations: ${files[0].slice(0, 4)} to ${files.at(-1).slice(0, 4)}.`,
	''
];
const put = (object) =>
	schema.push(`-- migration ${createdIn.get(object.name) ?? '?'}`, `${object.sql.trim()};`, '');
const heading = (title) =>
	schema.push(`-- ${'='.repeat(70)}`, `-- ${title}`, `-- ${'='.repeat(70)}`, '');
// Tables and their indexes first, then the views, then the triggers: a view
// or a trigger may name any table, so every table exists before them.
for (const table of tables) {
	heading(table);
	for (const type of ['table', 'index']) of(table, type).forEach(put);
}
const views = objects.filter((object) => object.type === 'view');
if (views.length) {
	heading('views');
	views.forEach(put);
}
for (const table of [...tables, ...views.map((view) => view.name)]) {
	if (!of(table, 'trigger').length) continue;
	heading(`triggers on ${table}`);
	of(table, 'trigger').forEach(put);
}

// The file must be a complete description: loaded into an empty database it
// has to give exactly the objects the migrations give. That is what makes it
// usable as a single first migration, should the migrations ever be replaced.
const rebuilt = new DatabaseSync(':memory:', { enableForeignKeyConstraints: false });
rebuilt.exec(schema.join('\n'));
const listing = (database) =>
	database
		.prepare(
			`SELECT type, name, tbl_name, sql FROM sqlite_master
			 WHERE name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' AND sql IS NOT NULL
			 ORDER BY type, name`
		)
		.all()
		.map((object) => JSON.stringify(object));
const [fromMigrations, fromSchema] = [listing(db), listing(rebuilt)];
const missing = fromMigrations.filter((object) => !fromSchema.includes(object));
const extra = fromSchema.filter((object) => !fromMigrations.includes(object));
if (missing.length || extra.length) {
	console.error(
		`database/schema.sql does not rebuild the database: ${missing.length} objects missing, ${extra.length} different.`
	);
	process.exit(1);
}

// ---------- what each trigger does ----------
const stripComments = (sql) => sql.replace(/--[^\n]*/g, '').replace(/\/\*[\s\S]*?\*\//g, '');
const oneLine = (text) => text.replace(/\s+/g, ' ').trim();
// The columns a SET clause assigns: the name before each "=" that is not
// inside brackets, up to the WHERE of the statement.
function assignedColumns(clause) {
	const columns = [];
	let depth = 0;
	let start = 0;
	const take = (end) => {
		const name = clause.slice(start, end).match(/^\s*(\w+)\s*=/);
		if (name) columns.push(name[1]);
	};
	for (let index = 0; index < clause.length; index += 1) {
		const character = clause[index];
		if (character === '(') depth += 1;
		else if (character === ')') depth -= 1;
		else if (depth === 0 && character === ',') {
			take(index);
			start = index + 1;
		} else if (
			depth === 0 &&
			/^WHERE\b/i.test(clause.slice(index)) &&
			/\s/.test(clause[index - 1] ?? ' ')
		) {
			take(index);
			return columns;
		}
	}
	take(clause.length);
	return columns;
}

const triggers = objects
	.filter((object) => object.type === 'trigger')
	.map((object) => {
		const sql = stripComments(object.sql);
		const head = sql.match(
			/CREATE\s+TRIGGER\s+\S+\s+(BEFORE|AFTER|INSTEAD\s+OF)\s+(INSERT|DELETE|UPDATE)(?:\s+OF\s+([\w\s,]+?))?\s+ON\s+(\w+)\s*(?:FOR\s+EACH\s+ROW\s*)?(?:WHEN\s+([\s\S]*?))?\s*BEGIN\b([\s\S]*)\bEND\s*;?\s*$/i
		);
		if (!head) {
			console.error(`Cannot read trigger ${object.name}`);
			process.exit(1);
		}
		const [, timing, event, columns, table, when, body] = head;
		// What the statements of the body write, and for an update which columns.
		const writes = [];
		const note = (operation, target, columns = []) => {
			const found = writes.find((write) => write.operation === operation && write.table === target);
			if (found) found.columns.push(...columns);
			else writes.push({ operation, table: target, columns: [...columns] });
		};
		for (const statement of body.split(';')) {
			const insert = statement.match(/^\s*INSERT\s+(?:OR\s+\w+\s+)?INTO\s+(\w+)/i);
			const update = statement.match(/^\s*UPDATE\s+(?:OR\s+\w+\s+)?(\w+)\s+SET\b/i);
			const remove = statement.match(/^\s*DELETE\s+FROM\s+(\w+)/i);
			if (insert) {
				note('INSERT', insert[1]);
				// An upsert updates the table it inserts into.
				const upsert = statement.match(/\bDO\s+UPDATE\s+SET\b([\s\S]*)$/i);
				if (upsert) note('UPDATE', insert[1], assignedColumns(upsert[1]));
			} else if (update) {
				note('UPDATE', update[1], assignedColumns(statement.slice(update[0].length)));
			} else if (remove) {
				note('DELETE', remove[1]);
			}
		}
		return {
			name: object.name,
			table,
			timing: timing.toUpperCase(),
			event: event.toUpperCase(),
			columns: columns ? columns.split(',').map((column) => column.trim()) : null,
			when: when ? oneLine(when) : null,
			refuses: /\bRAISE\s*\(/i.test(body),
			writes
		};
	});

// The triggers a change fires. An update of given columns fires the triggers
// on any update and those on one of these columns.
const firedBy = (table, event, columns = null) =>
	triggers.filter(
		(trigger) =>
			trigger.table === table &&
			trigger.event === event &&
			(event !== 'UPDATE' ||
				!columns ||
				!trigger.columns ||
				trigger.columns.some((column) => columns.includes(column)))
	);
const describe = (trigger) => {
	const effects = [
		...trigger.writes.map(
			(write) =>
				`${write.operation.toLowerCase()}s \`${write.table}\`` +
				(write.columns.length ? ` (${[...new Set(write.columns)].join(', ')})` : '')
		),
		...(trigger.refuses ? ['can refuse the change'] : [])
	];
	const scope = trigger.columns ? ` of ${trigger.columns.map((c) => `\`${c}\``).join(', ')}` : '';
	return (
		`\`${trigger.name}\`${scope}: ${effects.join(', ') || 'writes nothing'}` +
		(trigger.when ? `. Only when \`${trigger.when}\`` : '') +
		` (migration ${createdIn.get(trigger.name) ?? '?'})`
	);
};

// Everything one change can set in motion, followed through the triggers it
// fires. A trigger that updates the row it fired on is followed once.
function chain(table, event, columns = null, depth = 0, seen = new Set()) {
	const lines = [];
	for (const trigger of firedBy(table, event, columns)) {
		lines.push(`${'  '.repeat(depth)}- ${describe(trigger)}`);
		if (seen.has(trigger.name)) continue;
		const further = new Set([...seen, trigger.name]);
		for (const write of trigger.writes) {
			lines.push(
				...chain(
					write.table,
					write.operation,
					write.operation === 'UPDATE' ? write.columns : null,
					depth + 1,
					further
				)
			);
		}
	}
	return lines;
}

const readme = [
	'# The database',
	'',
	'Written by `scripts/describe-database.mjs` (`npm run db:describe`) from the migrations; do not edit.',
	`It describes the database after migrations ${files[0].slice(0, 4)} to ${files.at(-1).slice(0, 4)}: ${tables.length} tables, ${objects.filter((object) => object.type === 'index').length} indexes, ${triggers.length} triggers.`,
	'The full definitions are in [schema.sql](schema.sql).',
	'',
	'## What a change sets in motion',
	'',
	'For each table and each kind of change: the triggers that fire, the tables they write, and,',
	'indented, what those writes fire in turn. An update names the columns it sets, and fires only the',
	'triggers on those columns. A condition is given as the trigger states it.',
	''
];
for (const table of tables) {
	const events = ['INSERT', 'UPDATE', 'DELETE'].filter((event) => firedBy(table, event).length);
	if (!events.length) continue;
	readme.push(`### ${table}`, '');
	for (const event of events) {
		readme.push(`**${event[0]}${event.slice(1).toLowerCase()}**`, '', ...chain(table, event), '');
	}
}
readme.push(
	'## What keeps each table up to date',
	'',
	'The tables that triggers write, with the triggers that write them. A table that is missing here',
	'is written only by the site itself or by migrations.',
	''
);
for (const table of tables) {
	const writers = triggers.filter((trigger) =>
		trigger.writes.some((write) => write.table === table)
	);
	if (!writers.length) continue;
	readme.push(`### ${table}`, '');
	for (const trigger of writers) {
		const operations = trigger.writes
			.filter((write) => write.table === table)
			.map((write) => write.operation.toLowerCase());
		readme.push(
			`- \`${trigger.name}\` (${operations.join(', ')}), on ${trigger.event.toLowerCase()} of \`${trigger.table}\``
		);
	}
	readme.push('');
}
readme.push(
	'## Tables without triggers of their own',
	'',
	tables
		.filter((table) => !triggers.some((trigger) => trigger.table === table))
		.map((table) => `\`${table}\``)
		.join(', '),
	''
);

const outputs = [
	['schema.sql', schema.join('\n')],
	['README.md', readme.join('\n')]
];
if (check) {
	const stale = outputs.filter(
		([name, text]) =>
			!existsSync(outputDirectory + name) || readFileSync(outputDirectory + name, 'utf8') !== text
	);
	if (stale.length) {
		console.error(
			`Out of date: ${stale.map(([name]) => `database/${name}`).join(', ')}. Run npm run db:describe.`
		);
		process.exit(1);
	}
	console.log('database/ matches the migrations.');
} else {
	mkdirSync(outputDirectory, { recursive: true });
	for (const [name, text] of outputs) writeFileSync(outputDirectory + name, text);
	console.log(
		`Wrote database/schema.sql and database/README.md: ${tables.length} tables, ${triggers.length} triggers, migrations up to ${files.at(-1).slice(0, 4)}.`
	);
}
