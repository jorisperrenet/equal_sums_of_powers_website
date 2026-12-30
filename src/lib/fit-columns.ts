// Sizes the columns of a results table on a narrow screen from what is in them.
//
// Left to itself, a table as wide as a phone gives the identity whatever the
// other columns leave over, which is about one term per line, so a single row
// runs down half the screen. Here the browser measures every column twice, as
// wide as its widest entry on one line and as narrow as its longest word, and
// the table is laid out from that:
//
//   * the category and the date are never broken: they get their full width;
//   * the identity gets the width of the longest identity on one line, but no
//     more than the screen. A longer identity is not broken: it stays on one
//     line and scrolls sideways within its own cell (.identity-scrolls in
//     layout.css), so that the other columns stay where they are;
//   * the tools and other columns get their widest entry on one line when that
//     is short, and otherwise room for it on two lines;
//   * the contributor is the column that gives way. If the table fits the
//     screen with the names broken over several lines, it is made to fit, and
//     nobody has to scroll sideways. If it cannot fit, the names get room for
//     two lines and the table scrolls sideways.
//
// On a wide screen the table is never made wider than its box. When not
// everything fits on one line there, the contributor gets room for two lines,
// the other columns their widths as above, and the identity all that is left.
// The columns that may be broken then narrow further, to three lines an entry,
// for as long as the longest identity does not fit on one line.

const NARROW = 640;
// The share of the screen the identity column may take; the width, in em, up
// to which a column keeps its widest entry on one line; and the room added to
// half an entry so that it breaks into two lines and not three.
const IDENTITY_SHARE = 0.94;
// The share of a wide screen the identity is given before the others.
const WIDE_IDENTITY_SHARE = 0.4;
const ONE_LINE_EM = 13;
const TWO_LINE_SLACK = 1.15;
// Columns that are never broken, by their heading.
const UNBROKEN = new Set(['Category', 'Date', 'Family']);

export function fitColumns(table: HTMLTableElement) {
	const box = table.parentElement;
	if (!box) return;
	let frame = 0;
	// The width of the box the columns were last sized for.
	let fitted = -1;

	function clear(headers: HTMLTableCellElement[]) {
		table.style.width = '';
		table.style.minWidth = '';
		table.style.removeProperty('--identity-width');
		table.classList.remove('identity-scrolls');
		for (const header of headers) {
			header.style.width = '';
			header.style.minWidth = '';
		}
	}

	function fit() {
		const headers = [...(table.tHead?.rows[0]?.cells ?? [])];
		clear(headers);
		const room = box!.clientWidth;
		fitted = room;
		if (!headers.length) return;
		const narrow = room < NARROW;
		table.classList.toggle('identity-scrolls', narrow);
		const measure = (state: string) => {
			table.classList.add(state);
			const widths = headers.map((header) => header.getBoundingClientRect().width);
			table.classList.remove(state);
			return widths;
		};
		const sum = (widths: number[]) => widths.reduce((total, width) => total + width, 0);
		// Every entry on one line, then every entry broken as far as it goes.
		const natural = measure('measuring-columns');
		if (sum(natural) <= room) return;
		const least = measure('measuring-columns-least');
		const em = Number.parseFloat(getComputedStyle(table).fontSize) || 14;
		const twoLines = (width: number) =>
			Math.min(width, Math.max(ONE_LINE_EM * em, (width / 2) * TWO_LINE_SLACK));
		const names = headers.map((header) => header.textContent?.trim() ?? '');
		const identity = names.indexOf('Identity');
		const contributor = names.indexOf('Contributor');
		const widths = natural.map((width, index) =>
			index === identity
				? narrow
					? Math.min(width, room * IDENTITY_SHARE)
					: least[index]
				: index === contributor
					? least[index]
					: UNBROKEN.has(names[index])
						? width
						: twoLines(width)
		);
		if (contributor >= 0) {
			const spare = room - sum(widths);
			widths[contributor] =
				spare >= 0 && narrow
					? // It fits: the names take what is left over, up to one line.
						Math.min(natural[contributor], least[contributor] + spare)
					: // It cannot fit: two lines for the names, and the table scrolls.
						Math.max(least[contributor], twoLines(natural[contributor]));
		}
		if (!narrow && identity >= 0) {
			// On a wide screen the identity takes what the other columns leave, and
			// the columns that may be broken give up room for it, each in proportion
			// to what it can spare. First down to three lines an entry, until the
			// longest identity is on one line; then, if the identity still has less
			// than its share, down to their longest word.
			const give = (wanted: number, floor: (index: number) => number) => {
				const short = wanted - (room - (sum(widths) - widths[identity]));
				const slack = widths.map((width, index) =>
					index === identity || UNBROKEN.has(names[index]) ? 0 : Math.max(0, width - floor(index))
				);
				const spare = sum(slack);
				if (short <= 0 || spare <= 0) return;
				const part = Math.min(1, short / spare);
				slack.forEach((room, index) => (widths[index] -= room * part));
			};
			give(natural[identity], (index) =>
				Math.max(least[index], (natural[index] / 3) * TWO_LINE_SLACK)
			);
			give(
				Math.min(natural[identity], Math.max(least[identity], room * WIDE_IDENTITY_SHARE)),
				(index) => least[index]
			);
		}
		const rounded = widths.map(Math.ceil);
		if (narrow && identity >= 0) {
			// The room for the identity itself, within the cell's padding.
			const cell = table.tBodies[0]?.rows[0]?.cells[identity];
			const style = cell ? getComputedStyle(cell) : null;
			const padding = style
				? Number.parseFloat(style.paddingLeft) +
					Number.parseFloat(style.paddingRight) +
					Number.parseFloat(style.borderRightWidth)
				: 0;
			table.style.setProperty('--identity-width', `${Math.floor(rounded[identity] - padding)}px`);
		}
		const total = sum(rounded);
		headers.forEach((header, index) => {
			// On a wide screen the identity takes whatever is left.
			if (!narrow && index === identity) return;
			header.style.width = `${rounded[index]}px`;
			header.style.minWidth = `${rounded[index]}px`;
		});
		if (total > room && narrow) {
			table.style.width = `${total}px`;
			table.style.minWidth = `${total}px`;
		}
	}

	// Once per frame at most: a resize and new rows often arrive together.
	const schedule = () => {
		cancelAnimationFrame(frame);
		frame = requestAnimationFrame(fit);
	};
	fit();
	// Only a new width calls for new columns. The observer also reports once
	// when it starts and again when the fit itself changes the table, and each
	// fit lays the whole table out three times: on a phone that was most of the
	// wait after opening a category.
	const resized = new ResizeObserver(() => {
		if (box.clientWidth !== fitted) schedule();
	});
	resized.observe(box);
	// The rows change when another page of the table is opened.
	const changed = new MutationObserver(schedule);
	if (table.tBodies[0]) changed.observe(table.tBodies[0], { childList: true });
	return {
		destroy() {
			cancelAnimationFrame(frame);
			resized.disconnect();
			changed.disconnect();
			clear([...(table.tHead?.rows[0]?.cells ?? [])]);
		}
	};
}
