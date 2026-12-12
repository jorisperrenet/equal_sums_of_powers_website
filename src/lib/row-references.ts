// A table row can cite several references (submission_resources): the tools or
// works it was found with, and the sources it was taken from. The page query
// joins the links to the rows of one page, so a row arrives once per link;
// foldReferences turns that back into one row with its reference ids.
export type ReferenceLink = {
	reference_id: number | null;
	reference_role: 'tool' | 'source' | null;
};

export type RowReferences = {
	// Tool links in the order the query returns them (the one attached last first).
	tool_reference_ids: number[];
	// Source links that are not also tool links.
	source_reference_ids: number[];
};

export function foldReferences<T extends { id: string }>(
	rows: (T & ReferenceLink)[]
): (T & RowReferences)[] {
	const folded = new Map<string, T & RowReferences>();
	for (const { reference_id, reference_role, ...rest } of rows) {
		const row = rest as unknown as T;
		let entry = folded.get(row.id);
		if (!entry) {
			entry = { ...row, tool_reference_ids: [], source_reference_ids: [] };
			folded.set(row.id, entry);
		}
		if (reference_id === null || reference_role === null) continue;
		const list = reference_role === 'tool' ? entry.tool_reference_ids : entry.source_reference_ids;
		if (!list.includes(reference_id)) list.push(reference_id);
	}
	for (const entry of folded.values()) {
		entry.source_reference_ids = entry.source_reference_ids.filter(
			(id) => !entry.tool_reference_ids.includes(id)
		);
	}
	return [...folded.values()];
}

// ORDER BY terms that put a row's tool links before its source links and, within
// each role, the link attached last first: a correction attaches the original
// work after the later one that was already there.
export const REFERENCE_LINK_ORDER = `CASE str.role WHEN 'tool' THEN 0 ELSE 1 END, str.rowid DESC`;
