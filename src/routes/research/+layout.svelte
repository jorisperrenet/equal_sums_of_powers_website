<script lang="ts">
	import { resolve } from '$app/paths';
	import 'katex/dist/katex.min.css';
	import './research.css';
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import { copyButtons } from '$lib/copy-buttons';
	import { wideMath } from '$lib/wide-math';
	import { hoverNotes } from '$lib/hover-notes';

	let { data, children } = $props();
</script>

<!-- Research pages are always loaded in full: their text is not part of the page data. -->
<div class="min-h-screen bg-[#f5f5f2] text-[#202020]" data-sveltekit-reload>
	<SiteHeader active="research">
		{#snippet links()}
			{#if data.editor}
				<span>Signed in as {data.editor.name}</span>
				<form method="POST" action="{resolve('/research/login/')}?/logout">
					<button class="cursor-pointer text-[#0645ad] hover:underline">Sign out</button>
				</form>
			{:else}
				<a href={resolve('/research/login/')} class="text-[#0645ad] hover:underline"
					>Editor sign-in</a
				>
			{/if}
		{/snippet}
	</SiteHeader>
	<main
		class="mx-auto max-w-6xl px-4 py-7 sm:px-6 sm:py-9"
		use:hoverNotes
		use:copyButtons
		use:wideMath
	>
		{@render children()}
	</main>
	<footer class="border-t border-[#b9b9b4] bg-white">
		<div class="mx-auto max-w-6xl px-4 py-4 text-xs text-[#555] sm:px-6">
			Research notes are written by invited editors. Every page keeps its full history, and every
			result is credited to its discoverer.
		</div>
	</footer>
</div>
