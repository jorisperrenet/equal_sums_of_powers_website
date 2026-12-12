// Copy buttons: every code block and displayed formula inside the container
// gets a small "Copy" button in its top right corner. Code is copied as
// written; a formula is copied as its LaTeX source. The container's content
// comes from rendered Markdown and changes on navigation, so it is watched.
export function copyButtons(container: HTMLElement) {
	function textOf(block: Element): string {
		const tex = block.querySelector('annotation[encoding="application/x-tex"]');
		return (tex ?? block.querySelector('code') ?? block).textContent?.trim() ?? '';
	}

	function decorate() {
		for (const block of container.querySelectorAll('.prose-research pre, .math-block')) {
			if (block.parentElement?.classList.contains('copy-wrap')) continue;
			const wrap = document.createElement('div');
			wrap.className = 'copy-wrap';
			block.replaceWith(wrap);
			const button = document.createElement('button');
			button.type = 'button';
			button.className = 'copy-button';
			button.textContent = 'Copy';
			button.setAttribute(
				'aria-label',
				block.matches('pre') ? 'Copy this code' : 'Copy this formula as LaTeX'
			);
			wrap.append(block, button);
		}
	}

	// A click on a heading's § link also copies the address of that section.
	async function onAnchorClick(anchor: HTMLAnchorElement) {
		try {
			await navigator.clipboard.writeText(anchor.href);
			anchor.dataset.copied = 'true';
			setTimeout(() => delete anchor.dataset.copied, 1500);
		} catch {
			// The address bar still shows the section link.
		}
	}

	async function onClick(event: MouseEvent) {
		const anchor =
			event.target instanceof Element
				? event.target.closest<HTMLAnchorElement>('a.heading-anchor')
				: null;
		if (anchor) {
			void onAnchorClick(anchor);
			return;
		}
		const button = event.target instanceof Element ? event.target.closest('.copy-button') : null;
		const block = button?.previousElementSibling;
		if (!button || !block) return;
		try {
			await navigator.clipboard.writeText(textOf(block));
			button.textContent = 'Copied';
		} catch {
			button.textContent = 'Press Ctrl+C';
			const selection = window.getSelection();
			selection?.removeAllRanges();
			const range = document.createRange();
			range.selectNodeContents(block);
			selection?.addRange(range);
		}
		setTimeout(() => (button.textContent = 'Copy'), 1500);
	}

	decorate();
	const observer = new MutationObserver(decorate);
	observer.observe(container, { childList: true, subtree: true });
	container.addEventListener('click', onClick);
	return {
		destroy() {
			observer.disconnect();
			container.removeEventListener('click', onClick);
		}
	};
}
