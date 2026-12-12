// Copying in research pages. Every code block and displayed formula inside the
// container gets a small "Copy" button in its top right corner (code as
// written, a formula as its LaTeX source), and copying any selected text gives
// the formulas in it as LaTeX. The container's content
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

	// Buttons that copy Markdown fetched from the page's source address: the
	// "copy" button after a heading (one section) and any element carrying
	// data-copy-source (the whole article). The text is handed to the clipboard
	// as a promise, which browsers accept only while the click is being handled.
	async function copyFrom(address: string, button: HTMLElement) {
		const label = button.textContent;
		const text = fetch(address).then((response) => {
			if (!response.ok) throw new Error(String(response.status));
			return response.text();
		});
		try {
			if (typeof ClipboardItem === 'function') {
				await navigator.clipboard.write([
					new ClipboardItem({
						'text/plain': text.then((value) => new Blob([value], { type: 'text/plain' }))
					})
				]);
			} else {
				await navigator.clipboard.writeText(await text);
			}
			button.textContent = 'Copied';
		} catch {
			button.textContent = 'Could not copy';
		}
		setTimeout(() => (button.textContent = label), 1500);
	}

	async function onClick(event: MouseEvent) {
		const target = event.target instanceof Element ? event.target : null;
		const anchor = target?.closest<HTMLAnchorElement>('a.heading-anchor');
		if (anchor) {
			void onAnchorClick(anchor);
			return;
		}
		const sectionButton = target?.closest<HTMLElement>('.heading-copy');
		if (sectionButton) {
			const section = encodeURIComponent(sectionButton.dataset.section ?? '');
			void copyFrom(`${location.pathname}source.md?section=${section}`, sectionButton);
			return;
		}
		const sourceButton = target?.closest<HTMLElement>('[data-copy-source]');
		if (sourceButton) {
			void copyFrom(sourceButton.dataset.copySource ?? '', sourceButton);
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

	// Copying a selection: every formula in it is copied as its LaTeX source
	// ($…$, or $$…$$ for a displayed one) instead of the rendered symbols, and
	// a selection that starts or ends inside a formula takes the whole formula.
	function onCopy(event: ClipboardEvent) {
		const selection = window.getSelection();
		if (!selection || selection.isCollapsed || !event.clipboardData) return;
		const range = selection.getRangeAt(0).cloneRange();
		const formulaAt = (node: Node) =>
			(node instanceof Element ? node : node.parentElement)?.closest('.katex-display, .katex');
		const first = formulaAt(range.startContainer);
		const last = formulaAt(range.endContainer);
		if (first) range.setStartBefore(first.closest('.katex-display') ?? first);
		if (last) range.setEndAfter(last.closest('.katex-display') ?? last);
		const fragment = range.cloneContents();
		if (!fragment.querySelector('.katex')) return;
		for (const extra of fragment.querySelectorAll('.copy-button, .heading-anchor, .heading-copy')) {
			extra.replaceWith();
		}
		for (const formula of fragment.querySelectorAll('.katex')) {
			const tex = formula.querySelector('annotation[encoding="application/x-tex"]')?.textContent;
			if (tex === null || tex === undefined) continue;
			const display = formula.closest('.katex-display');
			const source = tex.trim();
			(display ?? formula).replaceWith(display ? '$$' + source + '$$' : '$' + source + '$');
		}
		// Rendered off screen so that innerText keeps the line breaks between blocks.
		const holder = document.createElement('div');
		holder.style.cssText = 'position:fixed;left:-9999px;top:0;white-space:pre-wrap';
		holder.append(fragment);
		document.body.append(holder);
		event.clipboardData.setData('text/plain', holder.innerText);
		event.clipboardData.setData('text/html', holder.innerHTML);
		document.body.removeChild(holder);
		event.preventDefault();
	}

	decorate();
	const observer = new MutationObserver(decorate);
	observer.observe(container, { childList: true, subtree: true });
	container.addEventListener('click', onClick);
	container.addEventListener('copy', onCopy);
	return {
		destroy() {
			observer.disconnect();
			container.removeEventListener('click', onClick);
			container.removeEventListener('copy', onCopy);
		}
	};
}
