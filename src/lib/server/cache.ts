import type { D1Database } from '@cloudflare/workers-types';

// Cached entries never go stale: the key carries the version of the data, which
// triggers raise on every change to what is shown,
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

function versionOf(
	db: D1Database,
	versions: Versions,
	power: number | 'research' | PageVersion | null | undefined
): Promise<{ scope: string; version: number } | null> {
	const site = () =>
		(versions.site ??= db
			.prepare('SELECT version FROM site_version WHERE id = 1')
			.first<number>('version'));
	if (power === 'research') {
		versions.research ??= db
			.prepare('SELECT version FROM research_version WHERE id = 1')
			.first<number>('version');
		return versions.research.then((version) =>
			version === null ? null : { scope: 'research-', version }
		);
	}
	if (typeof power === 'string') {
		const named = (versions.named ??= db
			.prepare('SELECT name, version FROM page_versions')
			.all<{ name: string; version: number }>()
			.then((rows) => new Map(rows.results.map((row) => [row.name, row.version]))));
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
			reading = db
				.prepare('SELECT version FROM power_versions WHERE exponent = ?')
				.bind(power)
				.first<number>('version');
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
			'multigrade-shapes',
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
// The few lists that nearly every request reads are also kept in the memory of
// the running Worker, parsed: fetching one from the cache and parsing it again
// for each request was a good part of the CPU time of a page that is not itself
// cached (a selection of the Multigrade page nobody asked for before). The key
// carries the version, so a change of the data is a new entry; the values are
// frozen, since every request gets the same object.
const IN_MEMORY = /^(powers|multigrade-groups|parameterization-steps|equality-shapes\/\d+)$/;
const MAX_IN_MEMORY = 64;
const inMemory = new Map<string, unknown>();
function frozen<T>(value: T): T {
	if (value && typeof value === 'object' && !Object.isFrozen(value)) {
		Object.freeze(value);
		for (const inner of Object.values(value)) frozen(inner);
	}
	return value;
}
function remember<T>(cacheKey: string, key: string, value: T): T {
	if (!IN_MEMORY.test(key)) return value;
	if (inMemory.size >= MAX_IN_MEMORY) inMemory.delete(inMemory.keys().next().value!);
	inMemory.set(cacheKey, frozen(value));
	return value;
}

// Results larger than this are not kept in the database.
const MAX_STORED_LENGTH = 1_000_000;

// A read-through cache for D1 query results, in the Cloudflare Cache API of the
// data center serving the request. Each request pays one D1 read for the data
// version and nothing more for every cached piece. Without the Cache API (the
// dev server, *.workers.dev) every piece is computed directly. A version that
// cannot be read is an error of the request (hooks.server.ts answers 503):
// nothing is computed in its place.
//
// With `power` the entries are kept under the version of that power and
// outlive changes to the other powers. A category page uses it for everything
// it reads. With 'research' they are kept under research_version, for what
// comes from the research posts. With a name ('categories', 'multigrade',
// 'references', 'search-claims') they are kept under the version of that name
// in page_versions.
//
// The Cache API is one cache per data center, and visitors and crawlers arrive
// at many: a list every page needs (the two thousand categories, the shapes of
// the families) was read in full again in each of them. Such a result (STORED
// above) is therefore also kept as one row of stored_results: a data center that does not have it reads that one row. The row of a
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
		if (!versions.skipCache && inMemory.has(cacheKey)) return inMemory.get(cacheKey) as never;
		const hit = versions.skipCache ? undefined : await cache.match(cacheKey);
		if (hit) return remember(cacheKey, key, await hit.json());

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
			const row = await db
				.prepare('SELECT value FROM stored_results WHERE name = ? AND stamp = ?')
				.bind(name, stamp)
				.first<string>('value');
			if (row !== null) {
				keep(row);
				return remember(cacheKey, key, JSON.parse(row));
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
		// Through JSON, as every later request gets it.
		return remember(cacheKey, key, IN_MEMORY.test(key) ? JSON.parse(text) : value);
	};
}
