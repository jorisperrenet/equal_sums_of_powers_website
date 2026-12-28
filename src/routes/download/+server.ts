import type { R2Bucket, R2ObjectBody } from '@cloudflare/workers-types';
import type { RequestHandler } from './$types';
import { buildFullExport } from '$lib/server/full-export';

// Every solution in one CSV file (src/lib/server/full-export.ts). The file is
// kept in the bucket and handed over as it is: a download reads nothing from
// the database. A copy older than a day is still handed over, and a new one is
// built behind that request for the next; only the very first request waits
// for the file to be built.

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

	const kept = await bucket.get(KEY);
	if (kept) {
		if (Date.now() - kept.uploaded.getTime() > DAY) {
			platform.ctx.waitUntil(
				build(bucket, platform.env.DB).catch((cause) => {
					console.error(
						'building the export failed:',
						cause instanceof Error ? cause.message : cause
					);
				})
			);
		}
		return file(kept.body, kept.uploaded);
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
