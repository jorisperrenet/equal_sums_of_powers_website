import { describe, expect, it } from 'vitest';
import { isDatabaseError, unavailable } from './database-error';

describe('isDatabaseError', () => {
	it('recognises an error of D1, also as the cause of another', () => {
		const failed = new Error('D1_ERROR: Network connection lost.');
		expect(isDatabaseError(failed)).toBe(true);
		expect(isDatabaseError(new Error('loading the page failed', { cause: failed }))).toBe(true);
	});

	it('leaves other errors alone', () => {
		expect(isDatabaseError(new Error('Unexpected token in JSON'))).toBe(false);
		expect(isDatabaseError('D1_ERROR')).toBe(false);
		expect(isDatabaseError(null)).toBe(false);
	});
});

describe('unavailable', () => {
	it('answers 503, asks to come back, and may not be kept', () => {
		const response = unavailable();
		expect(response.status).toBe(503);
		expect(response.headers.get('retry-after')).toBe('30');
		expect(response.headers.get('cache-control')).toBe('no-store');
	});
});
