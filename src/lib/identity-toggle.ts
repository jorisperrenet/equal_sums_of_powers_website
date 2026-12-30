// A click, a tap or the Enter key on an identity that is cut off shows it in
// full, and another one cuts it off again (.identity-line in layout.css).
// Selecting part of it with the pointer is not a click on it. While it is
// shown in full, a button at the end of its last line copies the identity as plain text with
// carets, which is the title of its cell.
export function toggleIdentity(event: MouseEvent | KeyboardEvent) {
	if ((event.target as Element).closest('.identity-copy')) return;
	if (event instanceof KeyboardEvent) {
		if (event.key !== 'Enter' && event.key !== ' ') return;
		event.preventDefault();
	} else if (window.getSelection()?.toString()) {
		return;
	}
	const line = event.currentTarget as HTMLElement;
	const cell = line.parentElement!;
	if (!line.classList.toggle('open')) {
		line.querySelector('.identity-copy')?.remove();
		return;
	}
	const button = document.createElement('button');
	button.type = 'button';
	button.className = 'identity-copy';
	button.textContent = 'Copy';
	button.addEventListener('click', async () => {
		try {
			await navigator.clipboard.writeText(cell.title);
			button.textContent = 'Copied';
		} catch {
			button.textContent = 'Could not copy';
		}
		setTimeout(() => (button.textContent = 'Copy'), 1500);
	});
	line.append(button);
}
