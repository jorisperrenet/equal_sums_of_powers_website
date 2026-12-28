import type {
	D1Database,
	R2Bucket,
	SendEmail,
	ExecutionContext,
	IncomingRequestCfProperties
} from '@cloudflare/workers-types';

declare global {
	// A fingerprint of the server-side code, set at build time (vite.config.ts).
	const __DATA_SHAPE__: string;

	namespace App {
		interface Locals {
			// Typeset HTML of research pages by marker name, put into the response by
			// src/hooks.server.ts: "html", "sources" and "further" of an article, and
			// the titles and excerpts of the research index.
			researchHtml?: Record<string, string>;
			// Set when a read of the database failed: the request is answered 503.
			databaseFailed?: boolean;
		}
		interface Platform {
			env: {
				DB: D1Database;
				// Holds the file of all solutions (src/routes/download/+server.ts).
				EXPORTS?: R2Bucket;
				// Change notifications to the site owner; all three are optional.
				NOTIFY_EMAIL?: SendEmail;
				NOTIFY_TO?: string;
				NOTIFY_FROM?: string;
				// Set in .dev.vars to report D1 rows read and written per request.
				COUNT_ROWS?: string;
			};
			ctx: ExecutionContext;
			caches: CacheStorage;
			cf?: IncomingRequestCfProperties;
		}
	}
}

export {};
