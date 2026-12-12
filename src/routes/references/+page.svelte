<script lang="ts">
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import { referenceHost, referenceTitleParts } from '$lib/reference-title';

	let { data } = $props();
</script>

<svelte:head>
	<title>Papers, tables and programs on equal sums of like powers — References</title>
	<meta
		name="description"
		content="The papers, solution tables, databases and search programs behind the archive of equal sums of like powers: Lander–Parkin–Selfridge, Elkies, Ekl, Resta–Meyrignac, Tomita, Piezas, Meyrignac's EulerNet and more, each with a link."
	/>
	<link rel="canonical" href="https://powersums.jorisperrenet.com/references/" />
	<meta name="robots" content="index,follow" />
	<meta
		property="og:title"
		content="Papers, tables and programs on equal sums of like powers — References"
	/>
	<meta
		property="og:description"
		content="The papers, solution tables, databases and search programs behind the archive of equal sums of like powers: Lander–Parkin–Selfridge, Elkies, Ekl, Resta–Meyrignac, Tomita, Piezas, Meyrignac's EulerNet and more, each with a link."
	/>
	<meta property="og:url" content="https://powersums.jorisperrenet.com/references/" />
	<meta property="og:site_name" content="Equal Sums of Powers" />
</svelte:head>

<div class="min-h-screen bg-[#f5f5f2] text-[#202020]">
	<SiteHeader active="references" />

	<main class="mx-auto max-w-6xl px-4 py-7 sm:px-6 sm:py-9">
		<div class="border-b-2 border-[#555] pb-3">
			<h1 class="font-serif text-3xl font-bold">References and Search Tools</h1>
			<p class="mt-1 max-w-3xl text-sm leading-6 text-[#444]">
				Sources, programs, databases, background material, and public code cited by the verified
				identity and search-coverage tables.
			</p>
		</div>

		{#if data.references.length}
			<ol class="mt-4 border border-[#aaa] bg-white text-sm">
				{#each data.references as reference, index (reference.id)}
					<li
						id={`reference-${reference.id}`}
						class="grid scroll-mt-4 gap-1 border-b border-[#ddd] px-3 py-3 last:border-b-0 sm:grid-cols-[3rem_1fr_auto] sm:gap-3"
					>
						<span class="font-bold">[{index + 1}]</span>
						<div class="min-w-0">
							<a
								href={reference.url}
								target="_blank"
								rel="noreferrer"
								title={reference.url}
								class="font-serif text-base text-[#0645ad] hover:underline"
								>{#each referenceTitleParts(reference.title) as part, at (at)}{#if part.kind === 'sup'}<sup
											>{part.text}</sup
										>{:else if part.kind === 'sub'}<sub>{part.text}</sub
										>{:else}{part.text}{/if}{/each} ↗</a
							>
							<p class="mt-0.5 truncate text-xs text-[#666]">{referenceHost(reference.url)}</p>
						</div>
						<span class="text-xs whitespace-nowrap text-[#666]"
							>cited {reference.usage_count.toLocaleString('en')}
							{reference.usage_count === 1 ? 'time' : 'times'}</span
						>
					</li>
				{/each}
			</ol>
		{:else}
			<p class="mt-4 border border-[#aaa] bg-white px-4 py-5 text-sm">No references recorded.</p>
		{/if}
	</main>

	<footer class="mt-8 border-t border-[#bbb] bg-white">
		<div
			class="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-2 px-4 py-5 text-xs text-[#666] sm:px-6"
		>
			<span>Equal Sums of Like Powers — community-maintained tables of verified identities.</span>
			<a
				href="https://github.com/jorisperrenet/equal_sums_of_powers_website"
				target="_blank"
				rel="noreferrer"
				class="text-[#0645ad] hover:underline focus:underline">Source code on GitHub ↗</a
			>
		</div>
	</footer>
</div>
