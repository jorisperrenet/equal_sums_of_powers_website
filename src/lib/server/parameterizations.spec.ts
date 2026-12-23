import { describe, expect, it } from 'vitest';
import { reachBySteps } from './parameterizations';

// Shapes are keyed "left,right" with left <= right.
describe('families that follow from a recorded one', () => {
	const euler = { left: 2, right: 2, grade: 'family' as const, post: 1 };

	it('keeps a recorded shape as it is', () => {
		const reached = reachBySteps([euler], []);
		expect([...reached.keys()]).toEqual(['2,2']);
		expect(reached.get('2,2')?.steps).toEqual([]);
	});

	it('splits a term with a solution of (k, 1, j): j - 1 more terms on one side', () => {
		// 353^4 = 30^4 + 120^4 + 272^4 + 315^4 is a solution of (4, 1, 4).
		const reached = reachBySteps([euler], [[1, 4]]);
		expect(reached.get('2,5')).toMatchObject({
			grade: 'family',
			post: 1,
			base: [2, 2],
			steps: [{ kind: 'split', j: 4 }]
		});
		// Splitting a term on each side takes two steps.
		expect(reached.get('5,5')?.steps).toHaveLength(2);
	});

	it('adds a solution side by side: its terms join the two sides', () => {
		const reached = reachBySteps([euler], [[2, 3]]);
		expect(reached.get('4,5')?.steps).toEqual([{ kind: 'add', p: 2, q: 3 }]);
		expect(reached.has('2,3')).toBe(false);
	});

	it('prefers a parametric family to an elliptic one, and the fewest steps', () => {
		const elliptic = { left: 1, right: 3, grade: 'elliptic' as const, post: 2 };
		const reached = reachBySteps([elliptic, euler], [[1, 4]]);
		// (1, 6) is one split from the elliptic family only.
		expect(reached.get('1,6')).toMatchObject({ grade: 'elliptic', post: 2 });
		// (4, 6) is one split of (1, 6) and unreachable from (2, 2) by threes... but
		// (2, 5) is reached from the parametric family first.
		expect(reached.get('2,5')).toMatchObject({ grade: 'family', post: 1 });
	});

	it('stays within sixty terms a side', () => {
		const reached = reachBySteps([euler], [[1, 30]]);
		expect([...reached.keys()].every((key) => Number(key.split(',')[1]) <= 60)).toBe(true);
	});
});
