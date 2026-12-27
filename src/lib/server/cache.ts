import type { D1Database } from '@cloudflare/workers-types';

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

// The versions one request has read, so that each is read once: the page cache
// (page-cache.ts) reads the version of the site or of the page's power together
// with that of the research pages, and every query cache of the same request
// uses those. The four named versions are read together when one is needed.
type Versions = {
	site?: Promise<number | null>;
	research?: Promise<number | null>;
	powers: Map<number, Promise<number | null>>;
	named?: Promise<Map<string, number>>;
	// Set on a developer's machine by scripts/measure-rows.mjs: act as a data
	// center that has nothing in its cache yet.
	skipCache?: boolean;
};
const perRequest = new WeakMap<object, Versions>();

export function requestVersions(platform: App.Platform | undefined): Versions {
	// The context is one object per request; the platform around it may be a copy.
	const request = platform?.ctx;
	if (!request) return { powers: new Map() };
	let versions = perRequest.get(request);
	if (!versions) perRequest.set(request, (versions = { powers: new Map() }));
	return versions;
}

const failsAsNull = <T>(reading: Promise<T | null>) => reading.catch(() => null);

function versionOf(
	db: D1Database,
	versions: Versions,
	power: number | 'research' | PageVersion | null | undefined
): Promise<{ scope: string; version: number } | null> {
	const site = () =>
		(versions.site ??= failsAsNull(
			db.prepare('SELECT version FROM site_version WHERE id = 1').first<number>('version')
		));
	if (power === 'research') {
		versions.research ??= failsAsNull(
			db.prepare('SELECT version FROM research_version WHERE id = 1').first<number>('version')
		);
		return versions.research.then((version) =>
			version === null ? null : { scope: 'research-', version }
		);
	}
	if (typeof power === 'string') {
		const named = (versions.named ??= db
			.prepare('SELECT name, version FROM page_versions')
			.all<{ name: string; version: number }>()
			.then((rows) => new Map(rows.results.map((row) => [row.name, row.version])))
			.catch(() => new Map<string, number>()));
		return named.then(async (named) => {
			const own = named.get(power);
			if (own !== undefined) return { scope: `${power}-`, version: own };
			const version = await site();
			return version === null ? null : { scope: '', version };
		});
	}
	if (power) {
		let reading = versions.powers.get(power);
		if (!reading) {
			reading = failsAsNull(
				db
					.prepare('SELECT version FROM power_versions WHERE exponent = ?')
					.bind(power)
					.first<number>('version')
			);
			versions.powers.set(power, reading);
		}
		return reading.then((version) =>
			version === null ? null : { scope: `power-${power}-`, version }
		);
	}
	return site().then((version) => (version === null ? null : { scope: '', version }));
}

// The results that are also kept in the database (see createQueryCache): what
// every page of a kind needs, and what a category page counts over all of its
// solutions, under a fixed set of keys. A key with a visitor's choice in it (a
// family, a filter, a shape, a page) does not match.
const STORED = new RegExp(
	'^(' +
		[
			'render-category-paths',
			'category-paths',
			'coverage/categories',
			'coverage/references',
			'home/search-claims',
			'home/recent',
			'parameterization-counts',
			'parameterization-steps',
			'parameterizations/grid',
			'parameterizations/all',
			'research-index',
			'references-page',
			'references',
			'reference-ids',
			'powers',
			'multigrade-groups',
			'sitemap',
			'sitemap-posts',
			'landing',
			// One per category: its counts, and the research pages about it.
			'(coverage|also|families|category-posts)/[a-z0-9-]+',
			// One per power.
			'(equality-shapes|categories|parameterization-grades|parameterization-own-shapes|multigrade-counts)/(\\d+|null)'
		].join('|') +
		')$'
);
// Results larger than this are not kept in the database.
const MAX_STORED_LENGTH = 1_000_000;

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
//
// The Cache API is one cache per data center, and visitors and crawlers arrive
// at many: a list every page needs (the two thousand categories, the shapes of
// the families) was read in full again in each of them. Such a result (STORED
// above) is therefore also kept as one row of stored_results (migration
// 0016): a data center that does not have it reads that one row. The row of a
// result is replaced when its version rises, so the table does not grow. Only
// results with a fixed, small set of keys are stored: each new one is a row
// written, and what a visitor can vary without end (a selection of the
// Multigrade page, a filter) would use up the rows a day may write.
export function createQueryCache(
	platform: App.Platform | undefined,
	origin: string,
	power?: number | 'research' | PageVersion | null
): QueryCache {
	const cache = platform?.caches?.default;
	const db = platform?.env.DB;
	const versions = requestVersions(platform);
	let dataVersion: Promise<{ scope: string; version: number } | null> | undefined;

	return async (key, compute) => {
		if (!cache || !db) return compute();
		dataVersion ??= versionOf(db, versions, power);
		const found = await dataVersion;
		if (found === null) return compute();
		const { scope, version } = found;

		const cacheKey = `${origin}/__cache/${__DATA_SHAPE__}/${scope}${version}/${key}`;
		const hit = versions.skipCache ? undefined : await cache.match(cacheKey);
		if (hit) return hit.json();

		const keep = (text: string) => {
			const response = new Response(text, {
				headers: {
					'content-type': 'application/json',
					'cache-control': `public, max-age=${MAX_AGE_SECONDS}`
				}
			});
			// The DOM and workers-types Response declarations differ; at runtime they are one class.
			const put = cache.put(cacheKey, response as unknown as Parameters<typeof cache.put>[1]);
			platform!.ctx.waitUntil(put);
		};

		const name = `${scope}${key}`;
		const stamp = `${__DATA_SHAPE__}/${version}`;
		const stored = STORED.test(key);
		if (stored) {
			// Before migration 0016 the table does not exist: compute as before.
			const row = await db
				.prepare('SELECT value FROM stored_results WHERE name = ? AND stamp = ?')
				.bind(name, stamp)
				.first<string>('value')
				.catch(() => null);
			if (row !== null) {
				keep(row);
				return JSON.parse(row);
			}
		}

		const value = await compute();
		const text = JSON.stringify(value);
		keep(text);
		if (stored && text.length <= MAX_STORED_LENGTH) {
			platform!.ctx.waitUntil(
				db
					.prepare(
						`INSERT INTO stored_results (name, stamp, value) VALUES (?, ?, ?)
						 ON CONFLICT (name) DO UPDATE SET stamp = excluded.stamp, value = excluded.value`
					)
					.bind(name, stamp, text)
					.run()
					.catch(() => undefined)
			);
		}
		return value;
	};
}
