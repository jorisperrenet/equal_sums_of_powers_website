<script lang="ts">
	import { onMount } from 'svelte';
	import { resolve } from '$app/paths';
	import '../../routes/research/research.css';
	import { GRADE_ABOUT, GRADE_LABEL, type Family } from '$lib/parameterization';
	import { wideMath } from '$lib/wide-math';

	// The infinite families known for what the page shows: one folded line, and
	// under it one folded entry per family with its formulas. `subject` names
	// what they parameterize, for the line that introduces them.
	// `prominent` shows them as a section of the page: a framed box with the
	// families listed under a heading. It starts folded, so that the solutions
	// of the page come first, unless `expanded` says the families are all the
	// page has to show. A visitor who opens it finds it open on the next
	// category too, and closed again after closing it: the choice is kept in the
	// browser (localStorage), for this site only.
	// `derived` is a family that follows from a recorded one of another shape
	// (src/lib/server/parameterizations.ts); it is shown, for the power `power`,
	// when the page has no family of its own.
	let {
		families,
		subject,
		prominent = false,
		expanded = false,
		// Under another name here: `derived` beside the rune $derived reads as a store.
		derived: follows = null,
		power
	}: {
		families: Family[];
		subject: string;
		prominent?: boolean;
		expanded?: boolean;
		derived?: DerivedFamily | null;
		power?: number;
	} = $props();

	type DerivedFamily = {
		grade: Family['grade'];
		slug: string;
		titleHtml: string;
		base: [number, number];
		steps: { kind: 'split' | 'add'; left: string[]; right: string[] }[];
	};

	// The text of a family is fetched when the family is first opened; sent
	// with the page, the texts of twenty families would weigh megabytes.
	let texts: Record<number, string | null> = $state({});
	let failed: Record<number, boolean> = $state({});
	async function open(family: Family, event: Event) {
		if (!(event.currentTarget as HTMLDetailsElement).open) return;
		if (family.html || family.id in texts) return;
		texts[family.id] = null;
		try {
			const response = await fetch(resolve(`/research/parameterizations/text/${family.slug}`));
			if (!response.ok) throw new Error(String(response.status));
			texts[family.id] = ((await response.json()) as { html: string }).html;
		} catch {
			failed[family.id] = true;
		}
	}

	const STORED = 'parameterizations-open';
	// What the visitor last chose; false until the browser has been asked.
	let preferred = $state(false);
	let asked = false;
	onMount(() => {
		try {
			preferred = localStorage.getItem(STORED) === '1';
		} catch {
			// Storage may be refused (private windows): the box then starts folded.
		}
		asked = true;
	});
	// Open where the families are all there is, and where the visitor chose so;
	// the box itself writes to this when it is opened or closed by hand.
	let isOpen = $derived(expanded || preferred);
	// A page that shows only the families keeps them open whatever was chosen,
	// and closing them there is not taken as a choice for the other pages.
	function remember(event: Event) {
		const open = (event.currentTarget as HTMLDetailsElement).open;
		if (!asked || expanded || open === preferred) return;
		preferred = open;
		try {
			localStorage.setItem(STORED, open ? '1' : '0');
		} catch {
			// Not kept; the choice still holds while the page is open.
		}
	}

	const count = (grade: Family['grade']) =>
		families.filter((family) => family.grade === grade).length;
</script>

<!-- Titles and texts are HTML produced by the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->

{#if families.length}
	<details
		class={[
			'parameterizations min-w-0 text-sm leading-6 text-[#333]',
			prominent && 'prominent mb-4 border border-[#888] bg-[#fbfbf8] px-3 py-2'
		]}
		bind:open={isOpen}
		ontoggle={remember}
	>
		<summary
			class={prominent
				? 'cursor-pointer font-serif text-lg font-bold text-[#202020]'
				: 'cursor-pointer font-bold text-[#0645ad] hover:underline'}
		>
			{#if prominent}
				Infinitely many solutions are known:
			{/if}
			{families.length}
			{families.length === 1 ? 'parameterization' : 'parameterizations'}
			<span class={['font-normal text-[#555]', prominent && 'font-sans text-sm']}>
				({[
					count('family') && `${count('family')} parametric`,
					count('elliptic') && `${count('elliptic')} on an elliptic curve`
				]
					.filter(Boolean)
					.join(', ')})
			</span>
		</summary>
		<p class="mt-1 max-w-3xl text-[#444]">
			Each of these gives infinitely many solutions of {subject}.
			<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
				>All parameterizations</a
			>
			·
			<a
				href={resolve('/research/parameterizations/submit/')}
				class="text-[#0645ad] hover:underline">Add one</a
			>
		</p>
		<ul class="mt-2 mb-2 space-y-1">
			{#each families as family (family.id)}
				<li class="border border-[#c9c9c4] bg-white">
					<details ontoggle={(event) => open(family, event)}>
						<summary class="cursor-pointer px-3 py-1.5">
							<span class="font-bold">{@html family.titleHtml}</span>
							<span class={['family-grade', family.grade]} title={GRADE_ABOUT[family.grade]}
								>{GRADE_LABEL[family.grade]}</span
							>
						</summary>
						<div class="border-t border-[#e2e2dd] px-3 py-2">
							{#if family.hereHtml}
								<div class="prose-research family-text family-here" use:wideMath>
									{@html family.hereHtml}
								</div>
							{/if}
							{#if family.html ?? texts[family.id]}
								<div class="prose-research family-text" use:wideMath>
									{@html family.html ?? texts[family.id]}
								</div>
							{:else if failed[family.id]}
								<p class="text-[#555]">The formulas could not be loaded here.</p>
							{:else}
								<p class="text-[#555]">Loading the formulas…</p>
							{/if}
							<p class="text-xs text-[#555]">
								<a
									data-sveltekit-reload
									href={resolve(`/research/${family.slug}/`)}
									class="text-[#0645ad] hover:underline">Page of this family, with its history</a
								>
							</p>
						</div>
					</details>
				</li>
			{/each}
		</ul>
	</details>
{:else if follows && prominent}
	<!-- No family of its own, but one follows from a recorded family. -->
	<details
		class="parameterizations prominent mb-4 min-w-0 border border-[#888] bg-[#fbfbf8] px-3 py-2 text-sm leading-6 text-[#333]"
		bind:open={isOpen}
		ontoggle={remember}
	>
		<summary class="cursor-pointer font-serif text-lg font-bold text-[#202020]">
			Infinitely many solutions are known, derived from another category
			<span class={['family-grade', follows.grade]} title={GRADE_ABOUT[follows.grade]}
				>{GRADE_LABEL[follows.grade]}</span
			>
		</summary>
		<p class="mt-1 max-w-3xl text-[#444]">
			No family is recorded for {subject} itself. One follows from
			<a
				data-sveltekit-reload
				href={resolve(`/research/${follows.slug}/`)}
				class="font-bold text-[#0645ad] hover:underline">{@html follows.titleHtml}</a
			>, a family with {follows.base[0]} against {follows.base[1]} terms, in
			{follows.steps.length === 1 ? 'one step' : `${follows.steps.length} steps`}:
		</p>
		<ol class="mt-1 mb-1 max-w-3xl list-decimal space-y-1 pl-6 text-[#333]">
			{#each follows.steps as step, index (index)}
				<li>
					{#if step.kind === 'split'}
						Multiply every term by {step.left[0]} and replace one term {step.left[0]}·<i>x</i> by
						the
						{step.right.length} terms {step.right.map((term) => `${term}·x`).join(', ')}, since
					{:else}
						Add, side by side, the solution
					{/if}
					<span class="break-words"
						>{#each step.left as term, at (at)}{at ? ' + ' : ''}{term}<sup>{power}</sup>{/each} = {#each step.right as term, at (at)}{at
								? ' + '
								: ''}{term}<sup>{power}</sup>{/each}.</span
					>
				</li>
			{/each}
		</ol>
		<p class="text-xs text-[#555]">
			Each step keeps the family infinite; the solutions it gives are built from those of the
			family.
			<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
				>All parameterizations</a
			>
		</p>
	</details>
{/if}
