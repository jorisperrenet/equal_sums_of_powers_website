// Categories that record only solutions meeting a condition beyond the equation
// itself (migration 0037). Each entry names the condition for headings and chips
// and checks a verified, normalized solution: the left side holds the lone term
// when left_count is 1. scripts/check-database.mjs audits the same conditions.
//
// (4, 1, 4) is restricted too, to its elliptic-curve families, but that check
// lives in src/lib/elliptic-family.ts because it also records the family.

export type CategoryCondition = {
	/** Short form for chips, e.g. "7 ∤ a". */
	short: string;
	/** Phrase for headings and descriptions, e.g. "lone term prime to 7". */
	phrase: string;
	/** Explanation shown under the heading of the category page. */
	about?: string;
	/** Error message when a solution fails the condition, or null when it holds. */
	check: (left: bigint[], right: bigint[]) => string | null;
};

export const LONE_TERM_PRIME_TO_7_CATEGORY = '6-1-7-coprime-7';

export const CATEGORY_CONDITIONS: Record<string, CategoryCondition> = {
	[LONE_TERM_PRIME_TO_7_CATEGORY]: {
		short: '7 ∤ a',
		phrase: 'lone term prime to 7',
		about:
			'Most solutions of (6, 1, 7) have the lone term a divisible by 7. This restricted category is interesting for the study of possible solutions of (6, 1, 6), as the lone term there must be prime to 7.',
		check: (left) =>
			left[0] % 7n === 0n
				? `This category records only solutions whose lone term a is not divisible by 7, and ${left[0]} = 7 · ${left[0] / 7n}.`
				: null
	}
};

// Closed categories: each holds the solutions it has and takes no more. The
// four below hold the one smallest known solution of numbers of terms that the
// site otherwise has no category for (migration 0093); with terms that small
// they would fill with solutions that say nothing new.
export const CLOSED_CATEGORIES = new Set(['9-7-8', '10-8-9', '11-7-11', '11-9-10']);

// What a submission to a closed category is told, or null for an open one.
export function closedCategory(categoryId: string): string | null {
	return CLOSED_CATEGORIES.has(categoryId)
		? 'This category is closed: it records the smallest known solution only and accepts no further solutions.'
		: null;
}

// Categories that take new solutions only below a largest term. (9, 6, 6) and
// (9, 5, 7) have a parametric family since December 2026 (migration 0006),
// which gives as many solutions as one cares to compute; those with all terms
// below 10^12 are listed (migration 0007). A new solution below that bound is
// one the family does not give; above it the list would only fill up. The
// larger solutions stored before the family was found stay.
//
// (6, 3, 3) has thirteen polynomial families for k = 2, 6; their solutions
// with all terms below 10^7 are listed (migration 0018). Its cap is 10^7
// (migration 0017), and the two larger solutions stored before it stay.
//
// (5, 1, 5) has Sastry's family; all its members below 10^10, the cap, are
// listed (migrations 0059 and 0062).
// (5, 2, 4) likewise has the families of Sastry and Tomita: members below 10^7,
// its cap, are listed (migration 0061).
//
// The power-16 categories below have no family, but their solutions are too
// plentiful to list in full: a lattice search of December 2026 found thousands
// in each, and the count roughly quadruples for every 5 added to the largest
// term. Ten power-17 and three power-18 categories follow them since a sieve
// of 30 December 2026 found hundreds to thousands more in each.
type TermCap = { cap: bigint; reason: 'family' | 'plentiful' };

export const TERM_CAPS: Record<string, TermCap> = {
	'9-6-6': { cap: 10n ** 12n, reason: 'family' },
	'9-5-7': { cap: 10n ** 12n, reason: 'family' },
	'6-3-3': { cap: 10n ** 7n, reason: 'family' },
	'5-1-5': { cap: 10n ** 10n, reason: 'family' },
	'5-2-4': { cap: 10n ** 7n, reason: 'family' },
	'16-14-14': { cap: 100n, reason: 'plentiful' },
	'16-14-15': { cap: 70n, reason: 'plentiful' },
	'16-14-16': { cap: 70n, reason: 'plentiful' },
	'16-14-17': { cap: 70n, reason: 'plentiful' },
	'16-14-18': { cap: 70n, reason: 'plentiful' },
	'16-14-19': { cap: 70n, reason: 'plentiful' },
	'16-15-15': { cap: 80n, reason: 'plentiful' },
	'16-15-16': { cap: 60n, reason: 'plentiful' },
	'16-15-17': { cap: 60n, reason: 'plentiful' },
	'16-15-18': { cap: 60n, reason: 'plentiful' },
	'17-11-23': { cap: 90n, reason: 'plentiful' },
	'17-12-22': { cap: 90n, reason: 'plentiful' },
	'17-13-20': { cap: 90n, reason: 'plentiful' },
	'17-13-21': { cap: 90n, reason: 'plentiful' },
	'17-14-19': { cap: 90n, reason: 'plentiful' },
	'17-14-20': { cap: 90n, reason: 'plentiful' },
	'17-15-18': { cap: 90n, reason: 'plentiful' },
	'17-15-19': { cap: 90n, reason: 'plentiful' },
	'17-16-17': { cap: 90n, reason: 'plentiful' },
	'17-16-18': { cap: 90n, reason: 'plentiful' },
	'18-16-17': { cap: 90n, reason: 'plentiful' },
	'18-16-18': { cap: 90n, reason: 'plentiful' },
	'18-16-19': { cap: 90n, reason: 'plentiful' }
};

// What a submission whose largest term is `largest` is told when the category
// has a cap and the term reaches it, or null.
export function cappedCategory(categoryId: string, largest: bigint): string | null {
	const entry = TERM_CAPS[categoryId];
	if (entry === undefined || largest < entry.cap) return null;
	return entry.reason === 'family'
		? `This category takes new solutions only with all terms below 10^${entry.cap.toString().length - 1}: a parametric family gives infinitely many larger ones.`
		: `This category takes new solutions only with all terms below ${entry.cap}: larger solutions are too plentiful to list.`;
}

export function categoryCondition(categoryId: string): CategoryCondition | undefined {
	return CATEGORY_CONDITIONS[categoryId];
}
