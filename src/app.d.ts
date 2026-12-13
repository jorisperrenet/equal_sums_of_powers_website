import type {
	D1Database,
	SendEmail,
	ExecutionContext,
	IncomingRequestCfProperties
} from '@cloudflare/workers-types';

declare global {
	namespace App {
		interface Locals {
			// The HTML of a research page, put into the response by src/hooks.server.ts.
			researchHtml?: { html: string; sources: string; further: string };
		}
		interface Platform {
			env: {
				DB: D1Database;
				// Change notifications to the site owner; all three are optional.
				NOTIFY_EMAIL?: SendEmail;
				NOTIFY_TO?: string;
				NOTIFY_FROM?: string;
			};
			ctx: ExecutionContext;
			caches: CacheStorage;
			cf?: IncomingRequestCfProperties;
		}
	}
}

export {};
