import { referenceTitleParts } from './reference-title';
import { describe, expect, it } from 'vitest';
import { foldReferences } from './row-references';

describe('foldReferences', () => {
	it('folds one row per link into one row per submission, keeping the row order', () => {
		const rows = foldReferences([
			{ id: 'a', username: 'x', reference_id: 147, reference_role: 'tool' as const },
			{ id: 'a', username: 'x', reference_id: 146, reference_role: 'tool' as const },
			{ id: 'a', username: 'x', reference_id: 147, reference_role: 'source' as const },
			{ id: 'a', username: 'x', reference_id: 76, reference_role: 'source' as const },
			{ id: 'b', username: 'y', reference_id: null, reference_role: null }
		]);
		expect(rows).toEqual([
			{ id: 'a', username: 'x', tool_reference_ids: [147, 146], source_reference_ids: [76] },
			{ id: 'b', username: 'y', tool_reference_ids: [], source_reference_ids: [] }
		]);
	});
});

describe('referenceTitleParts', () => {
	it('raises exponents and lowers indices, leaving other text alone', () => {
		expect(referenceTitleParts('On x1^6 + a^4 = z^6, e < 10^18 (2003)')).toEqual([
			{ text: 'On x', kind: 'text' },
			{ text: '1', kind: 'sub' },
			{ text: '6', kind: 'sup' },
			{ text: ' + a', kind: 'text' },
			{ text: '4', kind: 'sup' },
			{ text: ' = z', kind: 'text' },
			{ text: '6', kind: 'sup' },
			{ text: ', e < 10', kind: 'text' },
			{ text: '18', kind: 'sup' },
			{ text: ' (2003)', kind: 'text' }
		]);
	});
});
