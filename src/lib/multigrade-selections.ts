// The selections of the Multigrade page that search engines may list.
//
// The page takes any combination of powers and numbers of terms, a million
// addresses. A hundred or so of them are systems the archive has solutions of:
// exactly the powers a stored multigrade holds for as written, alone or with one
// of the shapes stored for them. Those are pages of their own, with their own
// address as canonical, and the sitemap lists them. Every other combination is a
// view of the full list.
import { parseAlso } from './multigrade';

// "2,4,6" or "2,4,6|5,5".
export function selectionKey(powers: number[], shape: [number, number] | null) {
	return `${powers.join(',')}${shape ? `|${shape.join(',')}` : ''}`;
}

// The powers a group holds for as written: its largest power and the lower ones
// stored without a sign, in order.
export function writtenPowers(top: number, also: string) {
	return [
		...new Set([
			...parseAlso(also)
				.filter((entry) => !entry.signed)
				.map((entry) => entry.exponent),
			top
		])
	].sort((left, right) => left - right);
}

export function indexableSelections(groups: { powers: number[]; a: number; b: number }[]) {
	const keys = new Set<string>();
	for (const group of groups) {
		const powers = [...group.powers].sort((left, right) => left - right);
		// One power besides k = 1 is a category, not a multigrade.
		if (powers.filter((power) => power > 1).length < 2) continue;
		keys.add(selectionKey(powers, null));
		keys.add(selectionKey(powers, [group.a, group.b]));
	}
	return keys;
}

// The address of a selection, as the page's own links write it.
export function selectionAddress(key: string) {
	const [powers, shape] = key.split('|');
	return `https://powersums.jorisperrenet.com/multigrade/?k=${powers}${shape ? `&shape=${shape}` : ''}`;
}
