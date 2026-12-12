// Reference titles are stored as plain text, with powers written as a^4 and
// indices as x1. For display they are split into parts so that exponents and
// indices can be raised and lowered, as in the tables of identities.
export type TitlePart = { text: string; kind: 'text' | 'sup' | 'sub' };

export function referenceTitleParts(title: string): TitlePart[] {
	const parts: TitlePart[] = [];
	let last = 0;
	// An index is a number directly after a letter and before a caret (x1^6);
	// an exponent is the number, or single letter, after a caret.
	for (const match of title.matchAll(/(?<=[A-Za-z])(\d+)(?=\^)|\^(\d+|[a-z]\b)/g)) {
		if (match.index > last) parts.push({ text: title.slice(last, match.index), kind: 'text' });
		parts.push(
			match[1] !== undefined ? { text: match[1], kind: 'sub' } : { text: match[2], kind: 'sup' }
		);
		last = match.index + match[0].length;
	}
	if (last < title.length) parts.push({ text: title.slice(last), kind: 'text' });
	return parts;
}

// "math.stackexchange.com" for a reference's address, for display next to its title.
export function referenceHost(url: string): string {
	try {
		return new URL(url).hostname.replace(/^www\./, '');
	} catch {
		return '';
	}
}
