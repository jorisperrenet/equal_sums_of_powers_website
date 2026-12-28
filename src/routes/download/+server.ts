import type { R2Bucket, R2ObjectBody } from '@cloudflare/workers-types';
import type { RequestHandler } from './$types';
import { buildFullExport } from '$lib/server/full-export';

// Every solution in one CSV file (src/lib/server/full-export.ts). The file is
// kept in the bucket and handed over as it is: a download reads nothing from
// the database. A copy older than a day is built anew first, so the request
// that finds it old waits a few seconds and gets the new file.

export const trailingSlash = 'never';

const KEY = 'powersums-all.csv';
const LOCK = 'powersums-all.building';
const DAY = 24 * 60 * 60 * 1000;
// A build takes seconds; a marker older than this was left by one that failed.
const BUILD_TIME = 10 * 60 * 1000;

async function build(bucket: R2Bucket, db: App.Platform['env']['DB']) {
	const marker = await bucket.head(LOCK);
	if (marker && Date.now() - marker.uploaded.getTime() < BUILD_TIME) return null;
	await bucket.put(LOCK, '');
	try {
		const { text, rows } = await buildFullExport(db);
		await bucket.put(KEY, text, {
			httpMetadata: { contentType: 'text/csv; charset=utf-8' },
			customMetadata: { rows: String(rows) }
		});
		return text;
	} finally {
		await bucket.delete(LOCK);
	}
}

function file(body: R2ObjectBody['body'] | string, built: Date) {
	return new Response(body as BodyInit, {
		headers: {
			'content-type': 'text/csv; charset=utf-8',
			'content-disposition': `attachment; filename="powersums-${built.toISOString().slice(0, 10)}.csv"`,
			'last-modified': built.toUTCString(),
			'cache-control': 'public, max-age=3600'
		}
	});
}

export const GET: RequestHandler = async ({ platform }) => {
	const bucket = platform?.env.EXPORTS;
	if (!platform || !bucket) return new Response('The download is not available.', { status: 503 });

	const kept = await bucket.head(KEY);
	if (kept) {
		const fresh = Date.now() - kept.uploaded.getTime() <= DAY;
		// An old copy is rebuilt before it is handed over. If another request is
		// already building, or the build fails, the old copy is handed over.
		const text = fresh
			? null
			: await build(bucket, platform.env.DB).catch((cause) => {
					console.error(
						'building the export failed:',
						cause instanceof Error ? cause.message : cause
					);
					return null;
				});
		if (text !== null) return file(text, new Date());
		const copy = await bucket.get(KEY);
		if (copy) return file(copy.body, copy.uploaded);
	}
	const text = await build(bucket, platform.env.DB);
	if (text === null) {
		return new Response('The file is being built. Please try again in a minute.\n', {
			status: 503,
			headers: { 'retry-after': '60' }
		});
	}
	return file(text, new Date());
};
