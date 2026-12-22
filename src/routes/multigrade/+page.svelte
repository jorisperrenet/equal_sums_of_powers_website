<script lang="ts">
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';
	import 'katex/dist/katex.min.css';
	import { multigradeEquationTex } from '$lib/category-tex';
	import { resolve } from '$app/paths';
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import PowerStrip from '$lib/components/PowerStrip.svelte';
	import { formatDate } from '$lib/dates';
	import { hoverNotes } from '$lib/hover-notes';
	import { normalizeIdentity } from '$lib/identity';
	import { formatSignedSide, parseAlso, signedNote } from '$lib/multigrade';
	import { paginationPages } from '$lib/pagination';
	import { MATRIX_SIDE, matrixCell, shortCount, tint } from '$lib/category-matrix';
	import { stickyHeader } from '$lib/sticky-header';
	import { parseStoredTerms } from '$lib/terms';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	// The address of the page for these powers and this shape.
	function href(powers: number[], shape: [number, number] | null = null, page = 1) {
		const parts = [
			powers.length ? `k=${powers.join(',')}` : '',
			shape ? `shape=${shape.join(',')}` : '',
			page > 1 ? `page=${page}` : ''
		].filter(Boolean);
		return `${resolve('/multigrade/')}${parts.length ? `?${parts.join('&')}` : ''}`;
	}

	// A click adds or removes a power.
	function toggled(power: number) {
		return data.picked.includes(power)
			? data.picked.filter((other) => other !== power)
			: [...data.picked, power].sort((left, right) => left - right);
	}

	// The cell of the grid under the pointer.
	let hovered = $state<{
		a: number;
		b: number;
		count: number;
		within: boolean;
		sets: string[];
	} | null>(null);
	// KaTeX, loaded after the page is shown, for the equation of a hovered cell.
	let renderTex = $state<((tex: string) => string) | null>(null);
	onMount(() => {
		import('katex').then(({ default: katex }) => {
			renderTex = (tex) => katex.renderToString(tex, { throwOnError: false });
		});
	});
	const solutions = (count: number) =>
		count
			? `${count.toLocaleString('en-US')} verified ${count === 1 ? 'solution' : 'solutions'}`
			: 'No solution yet';
	// What the readout beside the grid shows: the cell under the pointer, with a
	// line on why it is listed when the picked powers alone do not allow that
	// shape, and otherwise the selection (typeset by the server).
	const readout = $derived.by(() => {
		if (!hovered || !renderTex) {
			return { tex: data.readout, count: solutions(data.total) };
		}
		return {
			tex: renderTex(multigradeEquationTex([hovered.a, hovered.b], [data.picked.join(',')])),
			count:
				solutions(hovered.count) +
				(hovered.within
					? ''
					: `. Listed because ${hovered.count === 1 ? 'it also holds' : 'they also hold'} for further powers, which allow this many terms.`)
		};
	});

	// The powers of a row, the largest included, with the signed ones marked.
	function powersOf(row: PageData['rows'][number]) {
		const lower = parseAlso(row.also).filter((entry) => entry.exponent !== row.exponent);
		return [...lower, { exponent: row.exponent, signed: false }];
	}

	// The terms with the signs under which the powers agree: the stored signs of a
	// multigrade when it has them (one choice for all its powers), and otherwise
	// signs found for this power alone.
	function signedNoteOf(row: PageData['rows'][number], exponent: number) {
		if (row.signed_terms) {
			const [left, right] = (JSON.parse(row.signed_terms) as (number | string)[][]).map((side) =>
				side.map((term) => BigInt(term))
			);
			return `With these signs: ${formatSignedSide(left, exponent)} = ${formatSignedSide(right, exponent)}`;
		}
		return (
			signedNote(parseStoredTerms(row.left_terms), parseStoredTerms(row.right_terms), exponent) ||
			'Holds after changing the signs of some terms.'
		);
	}

	const pages = $derived(Math.ceil(data.total / data.pageSize));
	const title = $derived(
		data.picked.length
			? `Multigrades for k = ${data.picked.join(', ')} | Equal Sums of Like Powers`
			: 'Multigrades | Equal Sums of Like Powers'
	);
</script>

<svelte:head>
	<title>{title}</title>
	<meta
		name="description"
		content="Equal sums of like powers that hold for several powers at once: pick the powers and the numbers of terms."
	/>
	<link rel="canonical" href="https://powersums.jorisperrenet.com/multigrade/" />
	<meta
		name="robots"
		content={data.picked.length || data.page > 1 ? 'noindex,follow' : 'index,follow'}
	/>
</svelte:head>

<!-- The picker and the grid link to every combination of powers and shapes. The
     links are marked nofollow so that crawlers do not walk through all of them.
     Their addresses are built by href() above, on resolve().
     The typeset equation is HTML from KaTeX. -->
<!-- eslint-disable svelte/no-navigation-without-resolve, svelte/no-at-html-tags -->

<div class="min-h-screen bg-[#f5f5f2] text-[#202020]">
	<SiteHeader active="archive">
		<PowerStrip powers={data.powers} current="multigrade" />
		<nav class="border-t border-[#ddd] bg-white" aria-label="Powers and numbers of terms">
			<div class="mx-auto max-w-6xl px-4 py-2 text-sm sm:px-6">
				<p class="mb-1.5 text-[13px] text-[#555]">Pick the powers a solution must hold for.</p>
				<div class="flex flex-wrap pt-px pl-px">
					{#each data.counts as { power, count } (power)}
						{@const on = data.picked.includes(power)}
						{@const off = !on && count === 0}
						<a
							href={href(toggled(power))}
							data-sveltekit-noscroll
							rel="nofollow"
							aria-current={on ? 'true' : undefined}
							class={[
								'-mt-px -ml-px flex min-w-[40px] flex-col items-center border border-[#999] px-1.5 pt-0.5 pb-px leading-tight',
								on
									? 'bg-[#202020] font-bold text-white'
									: off
										? 'bg-[#f3f3f0] text-[#aaa]'
										: 'bg-white text-[#0645ad] hover:bg-[#f2f2ee]'
							]}
						>
							{power}
							<small
								class={['text-[11px]', on ? 'text-white' : off ? 'text-[#bbb]' : 'text-[#666]']}
								>{on ? '✓' : count ? count.toLocaleString('en-US') : '–'}</small
							>
						</a>
					{/each}
					{#if data.picked.length}
						<a
							href={href([])}
							data-sveltekit-noscroll
							rel="nofollow"
							class="ml-3 self-center text-[13px] text-[#0645ad] hover:underline">Clear</a
						>
					{/if}
				</div>
				{#if data.picked.length < 2}
					<p class="mt-2 text-[13px] text-[#555]">
						Pick two or more powers to see the numbers of terms.
					</p>
				{:else if data.grid.length}
					<div class="mt-2 flex flex-wrap items-start gap-x-8 gap-y-2">
						<!-- The grid takes the width it needs at full cell size, or all the room
						     there is; the cells then size themselves (layout.css). -->
						<div
							class="max-w-full overflow-x-auto"
							style={`width: min(100%, ${data.columns.length * matrixCell(data.columns.length) + MATRIX_SIDE}px)`}
						>
							<div
								class="category-matrix-fit"
								style={`--columns: ${data.columns.length}; --matrix-cell: ${matrixCell(data.columns.length)}px; min-width: ${data.columns.length * 11 + MATRIX_SIDE}px`}
							>
								<table
									class="category-matrix"
									aria-label="Numbers of terms: a on one side, b on the other"
									onmouseleave={() => (hovered = null)}
								>
									<thead>
										<tr>
											<th class="corner" title="a terms on one side, b terms on the other">a \ b</th
											>
											{#each data.columns as b (b)}<th class={b % 2 ? 'odd' : undefined}>{b}</th
												>{/each}
										</tr>
									</thead>
									<tbody>
										{#each data.grid as row (row.a)}
											<tr>
												<th class="side">{row.a}</th>
												{#each data.columns as b (b)}
													{@const cell = row.cells.find((other) => other.b === b)}
													{#if !cell}
														<td></td>
													{:else if cell.count}
														{@const current = data.shape?.[0] === row.a && data.shape?.[1] === b}
														<td
															class={['has', !cell.within && 'beyond']}
															onmouseenter={() => (hovered = { a: row.a, ...cell })}
														>
															<a
																href={href(data.picked, current ? null : [row.a, b])}
																data-sveltekit-noscroll
																rel="nofollow"
																aria-current={current ? 'true' : undefined}
																aria-label={`${row.a} against ${b} terms: ${cell.count.toLocaleString('en-US')} verified`}
																class={[cell.within && tint(cell.count), current && 'current']}
																data-length={shortCount(cell.count).length}
																>{shortCount(cell.count)}</a
															>
														</td>
													{:else}
														<td class="has" onmouseenter={() => (hovered = { a: row.a, ...cell })}
															><span class="empty"></span></td
														>
													{/if}
												{/each}
											</tr>
										{/each}
									</tbody>
								</table>
							</div>
						</div>
						<!-- The equation of the cell under the pointer, or of the selection:
						     the numbers of terms and the powers it must hold for. -->
						<div class="min-w-56 flex-1" aria-live="off">
							<p class="overflow-x-auto text-base leading-7 whitespace-nowrap">
								{@html readout.tex}
							</p>
							<p class="text-[13px] text-[#555]">{readout.count}</p>
						</div>
					</div>
				{/if}
			</div>
		</nav>
	</SiteHeader>

	<main class="mx-auto max-w-6xl px-4 py-7 sm:px-6 sm:py-9" use:hoverNotes>
		<h1 class="font-serif text-2xl font-bold">
			{#if data.shape}
				Multigrades for k = {data.picked.join(', ')} with {data.shape[0]} against {data.shape[1]}
				terms
			{:else if data.picked.length}
				Multigrades for k = {data.picked.join(', ')}
			{:else}
				All multigrades
			{/if}
		</h1>
		<p class="mt-1 mb-4 text-sm text-[#555]">
			{#if data.picked.length}
				{data.total.toLocaleString('en-US')}
				{data.total === 1 ? 'solution holds' : 'solutions hold'} for {data.picked.length === 1
					? 'this power and at least one more'
					: 'all of these powers'}.
			{:else}
				Every solution on the site that holds for more than one power:
				{data.total.toLocaleString('en-US')} in all. Pick powers above to narrow the list.
			{/if}
		</p>
		{#if data.rows.length}
			<div class="overflow-x-auto border border-[#aaa] bg-white">
				<table class="w-full border-collapse text-sm" use:stickyHeader>
					<thead>
						<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold">Identity</th>
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
								>Holds for</th
							>
							<th class="min-w-40 border-r border-[#bbb] px-2 py-1.5 font-bold">Contributor</th>
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap">Date</th>
							<th class="min-w-44 px-2 py-1.5 font-bold whitespace-nowrap">Tools / sources</th>
						</tr>
					</thead>
					<tbody>
						{#each data.rows as row (row.id)}
							{@const identity = normalizeIdentity(row.left_terms, row.right_terms, {
								exponent: row.exponent,
								left_count: row.left_count,
								right_count: row.right_count,
								format: 'equality'
							})}
							<tr
								class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4] hover:bg-[#fffbdc]"
							>
								<td class="identity border-r border-[#ddd] py-2 pr-2 font-serif text-base">
									{#each identity.left as term, i (i)}<span class="term"
											>{#if i}<span class="px-1">+</span>{/if}{term}<sup><i>k</i></sup></span
										><wbr />{/each}{#each identity.right as term, i (i)}<span class="term"
											>{#if i}<span class="px-1">+</span>{:else}<span
													class="pr-2 pl-1 font-sans font-bold">=</span
												>{/if}{term}<sup><i>k</i></sup></span
										><wbr />{/each}
								</td>
								<td class="border-r border-[#ddd] px-2 py-2">
									k =
									{#each powersOf(row) as power, index (power.exponent)}
										{index ? ', ' : ''}{#if power.signed}<span
												class="hover-note whitespace-nowrap"
												role="button"
												tabindex="0"
												data-note={browser ? signedNoteOf(row, power.exponent) : undefined}
												>{power.exponent} (±)</span
											>{:else}{power.exponent}{/if}
									{/each}
								</td>
								<td class="border-r border-[#ddd] px-2 py-2">{row.username}</td>
								<td class="border-r border-[#ddd] px-2 py-2 whitespace-nowrap"
									>{#if row.date_note}<span
											class="hover-note"
											role="button"
											tabindex="0"
											data-note={row.date_note}>{formatDate(row.created_at)}</span
										>{:else}{formatDate(row.created_at)}{/if}</td
								>
								<td class="px-2 py-2 text-sm [overflow-wrap:anywhere]">
									{#if row.path}
										<a href={row.path} class="text-[#0645ad] hover:underline"
											>({row.exponent}, {row.left_count}, {row.right_count})</a
										>
									{:else}
										<!-- As on the category pages: the tool or method by name, then the
										     references as numbers; without a tool the first reference
										     carries its title. -->
										{#if row.tool_text}{row.tool_text}{/if}
										{#each row.resources as reference, index (reference.id)}
											{@const titled = !index && !row.tool_text}
											<a
												href={resolve(`/references/#reference-${reference.id}`)}
												title={titled ? undefined : reference.title}
												class={[
													titled ? '' : 'ml-1',
													titled || reference.role === 'tool'
														? 'text-[#0645ad] hover:underline'
														: 'text-[#555] hover:underline'
												]}>[{reference.number}]{titled ? ` ${reference.title}` : ''}</a
											>
										{/each}
									{/if}
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
			<p class="mt-2 text-xs text-[#666]">
				{data.total.toLocaleString('en-US')}
				{data.total === 1 ? 'solution' : 'solutions'}, sorted by highest term, smallest first.
			</p>
			{#if pages > 1}
				<nav
					class="mt-4 flex flex-wrap items-center justify-center gap-2 text-sm"
					aria-label="Result pages"
				>
					{#if data.page > 1}
						<a
							href={href(data.picked, data.shape, data.page - 1)}
							class="text-[#0645ad] hover:underline">← Previous</a
						>
					{/if}
					{#each paginationPages(data.page, pages) as page, index (`${page}-${index}`)}
						{#if page === null}
							<span class="px-1 text-[#777]" aria-hidden="true">…</span>
						{:else if page === data.page}
							<span
								class="border border-[#555] bg-[#e5e5e0] px-2 py-1 font-bold"
								aria-current="page">{page}</span
							>
						{:else}
							<a
								href={href(data.picked, data.shape, page)}
								class="border border-[#aaa] bg-white px-2 py-1 text-[#0645ad] hover:bg-[#f2f2ee] hover:underline"
								aria-label={`Page ${page}`}>{page}</a
							>
						{/if}
					{/each}
					{#if data.page < pages}
						<a
							href={href(data.picked, data.shape, data.page + 1)}
							class="text-[#0645ad] hover:underline">Next →</a
						>
					{/if}
				</nav>
			{/if}
		{:else}
			<p class="text-sm text-[#555]">No solution is known yet that holds for these powers.</p>
		{/if}
	</main>
</div>
