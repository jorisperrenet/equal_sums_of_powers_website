import type {
	D1Database,
	SendEmail,
	ExecutionContext,
	IncomingRequestCfProperties
} from '@cloudflare/workers-types';

declare global {
	namespace App {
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
