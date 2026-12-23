// Formulas within a line of a research page that are wider than the line.
//
// A formula breaks only at its relations and operators, so one long list of
// numbers, [0, 12, 125, …] = [5, 6, 133, …], stays in one piece and on a phone
// pushes the whole page sideways. Such a formula is marked here, and the style
// sheet then lets it scroll sideways within its own line (.math-wide in
// research.css). The content comes from rendered Markdown and changes on
// navigation, and what fits changes with the width of the window.
export function wideMath(container: HTMLElement) {
	let frame = 0;

	function mark() {
		for (const formula of container.querySelectorAll<HTMLElement>('.prose-research .katex')) {
			if (formula.closest('.katex-display, table')) continue;
			const line = formula.parentElement?.closest<HTMLElement>('p, li, dd, blockquote');
			if (!line) continue;
			formula.classList.remove('math-wide');
			const room = line.getBoundingClientRect().right;
			const pieces = [...formula.querySelectorAll('.base')];
			const wide = pieces.some((piece) => piece.getBoundingClientRect().right > room + 1);
			formula.classList.toggle('math-wide', wide);
		}
	}

	const schedule = () => {
		cancelAnimationFrame(frame);
		frame = requestAnimationFrame(mark);
	};
	mark();
	const changed = new MutationObserver((records) => {
		// Marking changes a class only; new content is what matters here.
		if (records.some((record) => record.type === 'childList')) schedule();
	});
	changed.observe(container, { childList: true, subtree: true });
	const resized = new ResizeObserver(schedule);
	resized.observe(container);
	return {
		destroy() {
			cancelAnimationFrame(frame);
			changed.disconnect();
			resized.disconnect();
		}
	};
}
