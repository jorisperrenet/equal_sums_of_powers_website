// Hover notes: any element with class "hover-note" and a data-note attribute
// shows its note in a small tip on hover, focus or tap. One action on a
// container handles every such element inside it, whether it comes from a
// table cell or from rendered Markdown. The tip uses fixed positioning, so
// scrolling containers do not clip it.
export function hoverNotes(container: HTMLElement) {
	let tip: HTMLElement | null = null;

	function hide() {
		tip?.remove();
		tip = null;
	}

	function show(target: HTMLElement) {
		hide();
		const note = target.dataset.note;
		if (!note) return;
		tip = document.createElement('span');
		tip.className = 'hover-note-tip';
		tip.setAttribute('role', 'tooltip');
		tip.textContent = note;
		document.body.appendChild(tip);
		const box = target.getBoundingClientRect();
		const width = tip.offsetWidth;
		tip.style.left = `${Math.max(8, Math.min(box.left, window.innerWidth - width - 8))}px`;
		tip.style.top = `${box.bottom + 4}px`;
	}

	const noteAt = (event: Event) =>
		event.target instanceof Element ? event.target.closest<HTMLElement>('.hover-note') : null;

	function onEnter(event: Event) {
		const target = noteAt(event);
		if (target) show(target);
	}
	function onLeave(event: Event) {
		if (noteAt(event)) hide();
	}
	function onKey(event: KeyboardEvent) {
		if (event.key === 'Escape') hide();
	}

	container.addEventListener('pointerover', onEnter);
	container.addEventListener('pointerout', onLeave);
	container.addEventListener('focusin', onEnter);
	container.addEventListener('focusout', onLeave);
	container.addEventListener('click', onEnter);
	container.addEventListener('keydown', onKey);
	window.addEventListener('scroll', hide, true);
	window.addEventListener('resize', hide);

	return {
		destroy() {
			hide();
			container.removeEventListener('pointerover', onEnter);
			container.removeEventListener('pointerout', onLeave);
			container.removeEventListener('focusin', onEnter);
			container.removeEventListener('focusout', onLeave);
			container.removeEventListener('click', onEnter);
			container.removeEventListener('keydown', onKey);
			window.removeEventListener('scroll', hide, true);
			window.removeEventListener('resize', hide);
		}
	};
}
