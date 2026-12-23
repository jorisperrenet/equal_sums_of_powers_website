<script lang="ts">
	import type { Snippet } from 'svelte';
	import { resolve } from '$app/paths';

	// The bar at the top of every page: the sections as tabs, then the Contribute
	// button. `links` adds page-specific links before the button, and `contribute`
	// replaces the button (the archive opens its form in place);
	// `children` is rendered under the bar. From desktop width up the bar stays at
	// the top of the window while the page scrolls (it is one line there; its
	// height is --site-bar in layout.css, which the sticky table headers sit
	// below). What is under the bar scrolls away as before. On a phone the bar is
	// two short rows: the title, then the tabs with the button at the right.
	let {
		active,
		links,
		contribute,
		children
	}: {
		active: 'archive' | 'research' | 'references';
		links?: Snippet;
		contribute?: Snippet;
		children?: Snippet;
	} = $props();

	const sections = [
		{ id: 'archive', label: 'Archive', href: resolve('/') },
		{ id: 'research', label: 'Research', href: resolve('/research/') },
		{ id: 'references', label: 'References', href: resolve('/references/') }
	] as const;
</script>

<header class="site-bar top-0 z-20 border-b border-[#b9b9b4] bg-white lg:sticky">
	<div class="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-x-6 px-4 sm:px-6">
		<!-- The bar has no vertical padding of its own: the title carries it, and the
		     tabs stretch over the full height of their row. -->
		<div class="flex items-center gap-2.5 py-2 sm:py-3">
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
			<a href={resolve('/')} class="font-serif text-lg font-bold text-[#202020] sm:text-xl"
				>Equal Sums of Like Powers</a
			>
		</div>
		<nav
			class="flex flex-wrap items-stretch gap-x-1 self-stretch text-sm max-sm:w-full"
			aria-label="Site navigation"
		>
			<!-- The sections as tabs. A tab is as tall as its row, so the line under
			     the current one always lies on the bottom edge of that row: the edge
			     of the bar when the bar is one line, and under the tabs when it wraps. -->
			{#each sections as section (section.id)}
				<a
					href={section.href}
					aria-current={section.id === active ? 'page' : undefined}
					class={[
						'flex items-center border-b-[3px] px-2 pt-1.5 pb-1 whitespace-nowrap sm:px-2.5 sm:pt-[11px] sm:pb-2',
						section.id === active
							? 'border-[#202020] font-bold text-[#202020]'
							: 'border-transparent text-[#0645ad] hover:border-[#bbb]'
					]}>{section.label}</a
				>
			{/each}
			{#if links}
				<span class="ml-2 flex flex-wrap items-center gap-3 py-2 text-[#555]"
					>{@render links()}</span
				>
			{/if}
			<span class="ml-2 flex items-center py-1 max-sm:ml-auto sm:py-2">
				{#if contribute}
					{@render contribute()}
				{:else}
					<a href={resolve('/#contribute')} data-sveltekit-reload class="site-button">Contribute</a>
				{/if}
			</span>
		</nav>
	</div>
</header>
{#if children}
	<div class="border-b border-[#b9b9b4] bg-white">
		{@render children()}
	</div>
{/if}
