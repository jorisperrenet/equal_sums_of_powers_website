// A read of the database that fails is an error of the request, never a reason
// to compute something else in its place: under load that made the database
// busier still. The request is answered 503, which no cache keeps, and which
// tells a crawler to come back later.

// D1 reports its errors with a message that starts with "D1_".
export function isDatabaseError(error: unknown): boolean {
	for (let at = error, depth = 0; at instanceof Error && depth < 5; at = at.cause, depth += 1) {
		if (/\bD1_/.test(at.message)) return true;
	}
	return false;
}

export function unavailable(): Response {
	return new Response('The database is busy. Please try again in a moment.\n', {
		status: 503,
		headers: {
			'content-type': 'text/plain; charset=utf-8',
			'retry-after': '30',
			'cache-control': 'no-store'
		}
	});
}
