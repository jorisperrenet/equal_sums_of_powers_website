// Cached entries never go stale: the key carries the version of the data, which
// triggers raise on every change to what is shown (migrations 0027 and 0082),
// and a fingerprint of the server-side code (__DATA_SHAPE__, vite.config.ts),
// so that results shaped by older code are never read by newer code. A deploy
// that leaves the server code alone keeps every entry: its pages are rendered
// again from the cached results without a single row read from the database.
// Entries for older versions are simply never requested again and age out.
const MAX_AGE_SECONDS = 30 * 24 * 60 * 60;

export type PageVersion = 'categories' | 'multigrade' | 'references' | 'search-claims';

export type QueryCache = <T>(key: string, compute: () => Promise<T>) => Promise<T>;

// A read-through cache for D1 query results, in the Cloudflare Cache API of the
// data center serving the request. Each request pays one D1 read for the data
// version and nothing more for every cached piece. Without the Cache API (the
// dev server, *.workers.dev) or before migration 0027 is applied, every piece is
// computed directly, exactly as before caching existed.
//
// With `power` the entries are kept under the version of that power (migration
// 0082) and outlive changes to the other powers. A category page uses it for
// everything it reads. With 'research' they are kept under research_version
// (migration 0055), for what comes from the research posts.
// With a name ('categories', 'multigrade', 'references', 'search-claims') they
// are kept under the version of that name in page_versions (migrations 0087
// and 0092). Until the migration that adds a name is applied, its entries are
// kept under the version of the site, which rises with every change.
export function createQueryCache(
	platform: App.Platform | undefined,
	origin: string,
	power?: number | 'research' | PageVersion | null
): QueryCache {
	const named = typeof power === 'string' && power !== 'research' ? power : null;
	const cache = platform?.caches?.default;
	const db = platform?.env.DB;
	let dataVersion: Promise<{ scope: string; version: number } | null> | undefined;

	return async (key, compute) => {
		if (!cache || !db) return compute();
		dataVersion ??= (async () => {
			if (named) {
				const row = await db
					.prepare(
						`SELECT (SELECT version FROM page_versions WHERE name = ?) AS own,
						        (SELECT version FROM site_version WHERE id = 1) AS site`
					)
					.bind(named)
					.first<{ own: number | null; site: number | null }>();
				if (row?.own != null) return { scope: `${named}-`, version: row.own };
				return row?.site != null ? { scope: '', version: row.site } : null;
			}
			const version = await (
				power === 'research'
					? db.prepare('SELECT version FROM research_version WHERE id = 1')
					: power
						? db.prepare('SELECT version FROM power_versions WHERE exponent = ?').bind(power)
						: db.prepare('SELECT version FROM site_version WHERE id = 1')
			).first<number>('version');
			if (version === null) return null;
			return {
				scope: power === 'research' ? 'research-' : power ? `power-${power}-` : '',
				version
			};
		})().catch(() => null);
		const found = await dataVersion;
		if (found === null) return compute();
		const { scope, version } = found;

		const cacheKey = `${origin}/__cache/${__DATA_SHAPE__}/${scope}${version}/${key}`;
		const hit = await cache.match(cacheKey);
		if (hit) return hit.json();

		const value = await compute();
		const response = new Response(JSON.stringify(value), {
			headers: {
				'content-type': 'application/json',
				'cache-control': `public, max-age=${MAX_AGE_SECONDS}`
			}
		});
		// The DOM and workers-types Response declarations differ; at runtime they are one class.
		const put = cache.put(cacheKey, response as unknown as Parameters<typeof cache.put>[1]);
		platform!.ctx.waitUntil(put);
		return value;
	};
}
