<script lang="ts">
	import type { Snippet } from 'svelte';
	import { resolve } from '$app/paths';

	// The bar at the top of every page. `links` adds page-specific links after
	// the section links; `children` is rendered under the bar, inside the header.
	let {
		active,
		links,
		children
	}: {
		active: 'archive' | 'research' | 'references';
		links?: Snippet;
		children?: Snippet;
	} = $props();

	const sections = [
		{ id: 'archive', label: 'Archive', href: resolve('/') },
		{ id: 'research', label: 'Research', href: resolve('/research/') },
		{ id: 'references', label: 'References', href: resolve('/references/') }
	] as const;
</script>

<header class="border-b border-[#b9b9b4] bg-white">
	<div
		class="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-x-6 gap-y-2 px-4 py-3 sm:px-6"
	>
		<div class="flex items-center gap-2.5">
			<a
				href="https://jorisperrenet.com/"
				aria-label="Joris Perrenet’s website"
				title="Joris Perrenet’s website"
			>
				<img
					src="/personal-logo.svg"
					alt="Joris Perrenet"
					width="22"
					height="24"
					class="h-6 w-auto"
				/>
			</a>
			<a href={resolve('/')} class="font-serif text-xl font-bold text-[#202020]"
				>Equal Sums of Like Powers</a
			>
		</div>
		<nav class="flex flex-wrap items-center gap-4 text-sm text-[#555]" aria-label="Site navigation">
			{#each sections as section (section.id)}
				{#if section.id === active}
					<a href={section.href} class="font-bold text-[#202020]" aria-current="page"
						>{section.label}</a
					>
				{:else}
					<a href={section.href} class="text-[#0645ad] hover:underline">{section.label}</a>
				{/if}
			{/each}
			{@render links?.()}
		</nav>
	</div>
	{@render children?.()}
</header>
