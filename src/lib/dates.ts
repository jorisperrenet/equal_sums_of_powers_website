// Dates arrive either as ISO strings ("2026-12-04T00:00:00Z") or in SQLite's
// "2026-12-04 10:20:30" form (UTC). 0001-01-01 is the unknown-date sentinel
// used by imported records.
function parse(value: string): Date {
	return new Date(value.includes('T') ? value : `${value.replace(' ', 'T')}Z`);
}

const dayFormat = new Intl.DateTimeFormat('en-GB', {
	day: '2-digit',
	month: 'short',
	year: 'numeric',
	timeZone: 'UTC'
});

const minuteFormat = new Intl.DateTimeFormat('en-GB', {
	day: '2-digit',
	month: 'short',
	year: 'numeric',
	hour: '2-digit',
	minute: '2-digit',
	timeZone: 'UTC'
});

export function formatDate(value: string | null | undefined): string {
	if (!value) return '';
	if (value.startsWith('0001-')) return 'Unknown';
	return dayFormat.format(parse(value));
}

export function formatDateTime(value: string | null | undefined): string {
	if (!value) return '';
	return minuteFormat.format(parse(value));
}
