// Counts the rows D1 reads and writes while one request is answered.
//
// Cloudflare limits the rows a database may read and write per day, and D1
// reports both numbers with every result, the local one included. With
// COUNT_ROWS set (in .dev.vars, so on a developer's machine only) the handle in
// hooks.server.ts wraps the database of each request in this counter and puts
// the totals in the response headers x-d1-rows-read, x-d1-rows-written and
// x-d1-queries. scripts/measure-rows.mjs reads them for a list of pages.

import type { D1Database, D1PreparedStatement } from '@cloudflare/workers-types';

// `heaviest` lists the statements by the rows they read, for finding what a
// page spends its rows on (response header x-d1-heaviest).
export type RowTotals = {
	read: number;
	written: number;
	queries: number;
	heaviest: Map<string, { read: number; runs: number }>;
};

type Statement = D1PreparedStatement;
type Meta = { rows_read?: number; rows_written?: number } | undefined;

export function countRows(db: D1Database): { db: D1Database; totals: RowTotals } {
	const totals: RowTotals = { read: 0, written: 0, queries: 0, heaviest: new Map() };
	const note = (meta: Meta, query: string) => {
		totals.queries += 1;
		totals.read += meta?.rows_read ?? 0;
		totals.written += meta?.rows_written ?? 0;
		const key = query.replace(/\s+/g, ' ').trim().slice(0, 90);
		const entry = totals.heaviest.get(key) ?? { read: 0, runs: 0 };
		entry.read += meta?.rows_read ?? 0;
		entry.runs += 1;
		totals.heaviest.set(key, entry);
	};
	// A batch must be handed the statements themselves, not their wrappers.
	const originals = new WeakMap<object, Statement>();
	const texts = new WeakMap<object, string>();
	const wrap = (statement: Statement, query: string): Statement => {
		const wrapped = new Proxy(statement, {
			get(target, property) {
				if (property === 'bind') {
					return (...values: unknown[]) => wrap(target.bind(...values), query);
				}
				if (property === 'all' || property === 'run') {
					return async () => {
						const result = await target[property]();
						note(result.meta, query);
						return result;
					};
				}
				// first() reports no numbers, so the same query is run with all().
				if (property === 'first') {
					return async (column?: string) => {
						const result = await target.all<Record<string, unknown>>();
						note(result.meta, query);
						const row = result.results[0];
						if (row === undefined) return null;
						return column === undefined ? row : (row[column] ?? null);
					};
				}
				const value = Reflect.get(target, property) as unknown;
				return typeof value === 'function' ? value.bind(target) : value;
			}
		});
		originals.set(wrapped, statement);
		texts.set(wrapped, query);
		return wrapped;
	};
	const counted = new Proxy(db, {
		get(target, property) {
			if (property === 'prepare') return (query: string) => wrap(target.prepare(query), query);
			if (property === 'batch') {
				return async (statements: Statement[]) => {
					const results = await target.batch(
						statements.map((statement) => originals.get(statement) ?? statement)
					);
					results.forEach((result, index) =>
						note(result.meta, texts.get(statements[index]) ?? 'batch statement')
					);
					return results;
				};
			}
			const value = Reflect.get(target, property) as unknown;
			return typeof value === 'function' ? value.bind(target) : value;
		}
	});
	return { db: counted, totals };
}
