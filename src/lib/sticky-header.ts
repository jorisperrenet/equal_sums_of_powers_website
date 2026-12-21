// Keeps the header row of a long table in view while the page scrolls past it,
// with CSS `position: sticky`, which the browser moves without any script.
//
// A sticky element only sticks inside its nearest scrolling ancestor, and the
// tables sit in a wrapper that scrolls sideways when a table is wider than the
// page. So the wrapper is told (class `sticky-head`, styled in layout.css) to
// stop being a scroll container whenever its table fits; a table that does
// not fit keeps the sideways scroll and an ordinary header.
export function stickyHeader(table: HTMLTableElement) {
	const wrapper = table.parentElement;
	if (!wrapper) return;

	function update() {
		// Measured as a scroll container, so that the answer does not depend on
		// the state left by the previous measurement.
		wrapper!.classList.remove('sticky-head');
		wrapper!.classList.toggle('sticky-head', wrapper!.scrollWidth <= wrapper!.clientWidth);
	}

	update();
	const observer = new ResizeObserver(update);
	observer.observe(wrapper);
	return {
		destroy() {
			observer.disconnect();
			wrapper.classList.remove('sticky-head');
		}
	};
}
