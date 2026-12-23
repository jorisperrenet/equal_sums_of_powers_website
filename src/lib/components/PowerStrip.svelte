<script lang="ts">
	import { resolve } from '$app/paths';

	// The row of power tabs under the site bar, with the Multigrade tab at its
	// end and the link to the recent results on the right.
	let {
		powers,
		current
	}: {
		powers: { exponent: number; path: string; total: number }[];
		current: number | 'multigrade' | 'recent' | null;
	} = $props();

	function ordinal(value: number) {
		const remainder = value % 100;
		if (remainder >= 11 && remainder <= 13) return `${value}th`;
		if (value % 10 === 1) return `${value}st`;
		if (value % 10 === 2) return `${value}nd`;
		if (value % 10 === 3) return `${value}rd`;
		return `${value}th`;
	}
</script>

<!-- The paths of the powers come from the server. -->
<!-- eslint-disable svelte/no-navigation-without-resolve -->

<nav class="border-t border-[#ddd] bg-[#ecece8]" aria-label="Power groups">
	<div
		class="mx-auto flex max-w-6xl flex-wrap items-center gap-x-3 gap-y-2 px-4 py-1.5 sm:px-6 sm:py-2"
	>
		<span class="text-[13px] text-[#555] max-sm:hidden">Power</span>
		<!-- The tabs wrap onto a second row when the bar is too narrow for all of
		     them; each carries its own border, overlapping its neighbours' by a pixel. -->
		<div class="flex flex-wrap pt-px pl-px text-sm">
			{#each powers as group (group.exponent)}
				{@const selected = group.exponent === current}
				<a
					href={group.path}
					aria-current={selected ? 'page' : undefined}
					aria-label={`${ordinal(group.exponent)} powers`}
					title={group.total
						? `${ordinal(group.exponent)} powers`
						: `${ordinal(group.exponent)} powers: no results yet. Find the first one.`}
					class={[
						'-mt-px -ml-px min-w-[28px] border border-[#999] px-1 py-0.5 text-center sm:min-w-9 sm:px-2.5 sm:py-1',
						selected
							? 'bg-[#e5e5e0] font-bold text-[#202020]'
							: group.total
								? 'bg-white text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
								: 'bg-[#fdf8ea] text-[#8a6508] hover:bg-[#f8efd3] hover:underline'
					]}>{group.exponent}</a
				>
			{/each}
			<a
				href={resolve('/multigrade/')}
				aria-current={current === 'multigrade' ? 'page' : undefined}
				title="Solutions that hold for several powers at once"
				class={[
					'-mt-px -ml-px border border-[#999] px-1.5 py-0.5 text-center sm:px-2.5 sm:py-1',
					current === 'multigrade'
						? 'bg-[#e5e5e0] font-bold text-[#202020]'
						: 'bg-white text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
				]}>Multigrade</a
			>
			<!-- On a phone the link to the recent results is one more tab, so that it
			     does not take a row of its own. -->
			<a
				href={resolve('/')}
				aria-current={current === 'recent' ? 'page' : undefined}
				class={[
					'-mt-px -ml-px border border-[#999] px-1.5 py-0.5 text-center sm:hidden',
					current === 'recent'
						? 'bg-[#e5e5e0] font-bold text-[#202020]'
						: 'bg-white text-[#0645ad] hover:bg-[#f2f2ee]'
				]}>Recent</a
			>
		</div>
		<a
			href={resolve('/')}
			aria-current={current === 'recent' ? 'page' : undefined}
			class={[
				'ml-auto text-sm whitespace-nowrap max-sm:hidden',
				current === 'recent' ? 'font-bold text-[#202020]' : 'text-[#0645ad] hover:underline'
			]}
		>
			Recent results
		</a>
	</div>
</nav>
