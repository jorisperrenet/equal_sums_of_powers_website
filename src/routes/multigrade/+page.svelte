<script lang="ts">
	import { onMount } from 'svelte';
	import 'katex/dist/katex.min.css';
	import { multigradeEquationTex } from '$lib/category-tex';
	import { resolve } from '$app/paths';
	import { goto } from '$app/navigation';
	import { selectionKey } from '$lib/multigrade-selections';
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import PowerStrip from '$lib/components/PowerStrip.svelte';
	import Parameterizations from '$lib/components/Parameterizations.svelte';
	import { formatDate } from '$lib/dates';
	import { hoverNotes } from '$lib/hover-notes';
	import { normalizeIdentity } from '$lib/identity';
	import { toggleIdentity } from '$lib/identity-toggle';
	import { parseAlso } from '$lib/multigrade';
	import { splitPowers, storedEntries, writeEntries } from '$lib/signed-powers';
	import { capsOfSelection } from '$lib/multigrade-limits';
	import { paginationPages } from '$lib/pagination';
	import { MATRIX_SIDE, matrixCell, shortCount, tint } from '$lib/category-matrix';
	import { stickyHeader } from '$lib/sticky-header';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	// The address of the page for these powers and this shape.
	function href(
		powers: number[],
		shape: [number, number] | null = null,
		page = 1,
		largestFirst = false,
		signed = data.signed
	) {
		const parts = [
			powers.length ? `k=${powers.join(',')}` : '',
			shape ? `shape=${shape.join(',')}` : '',
			signed ? 'signed=1' : '',
			largestFirst ? 'order=largest' : '',
			page > 1 ? `page=${page}` : ''
		].filter(Boolean);
		return `${resolve('/multigrade/')}${parts.length ? `?${parts.join('&')}` : ''}`;
	}

	// A link to a selection. Only the selections that are pages of their own
	// (one power, or a system the archive has solutions of) get an address in the
	// page. The others, a million combinations, are reached by a click alone:
	// a crawler that reads addresses out of the page then finds none to walk.
	const ownPages = $derived(new Set(data.pages));
	function link(powers: number[], shape: [number, number] | null = null) {
		const address = href(powers, shape);
		if (
			!data.signed &&
			((powers.length <= 1 && !shape) || ownPages.has(selectionKey(powers, shape)))
		) {
			return { href: address };
		}
		// The address is built with resolve() in href().
		// eslint-disable-next-line svelte/no-navigation-without-resolve
		const open = () => goto(address, { noScroll: true });
		return {
			role: 'link' as const,
			style: 'cursor: pointer',
			tabindex: 0,
			onclick: open,
			onkeydown: (event: KeyboardEvent) => {
				if (event.key === 'Enter') open();
			}
		};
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
		closed: boolean;
		sets: string[];
	} | null>(null);
	// KaTeX, loaded after the page is shown, for the equation of a hovered cell.
	let renderTex = $state<((tex: string) => string) | null>(null);
	onMount(() => {
		import('katex').then(({ default: katex }) => {
			renderTex = (tex) => katex.renderToString(tex, { throwOnError: false });
		});
	});
	// Whether the grid also has the cells outside the limits of the picked powers:
	// those there only for their parameterizations, and those listed because their
	// solutions hold for further powers that allow this many terms. Off for a first visit, like the grid of the
	// categories, and kept in the browser under the same name, so one choice holds
	// for both; the selected cell stays whatever the choice.
	const GRID_FAMILIES = 'grid-parameterizations';
	let gridFamilies = $state(false);
	function setGridFamilies(shown: boolean) {
		gridFamilies = shown;
		try {
			localStorage.setItem(GRID_FAMILIES, shown ? '1' : '0');
		} catch {
			// Not kept; the choice still holds while the page is open.
		}
	}
	onMount(() => {
		try {
			gridFamilies = localStorage.getItem(GRID_FAMILIES) === '1';
		} catch {
			// Storage may be refused: the grid then leaves those cells out.
		}
	});
	const familiesOnly = (a: number, cell: { b: number; within: boolean }) =>
		!cell.within && !(data.shape?.[0] === a && data.shape?.[1] === cell.b);
	const hiddenCells = $derived(
		data.grid.reduce(
			(sum, row) => sum + row.cells.filter((cell) => familiesOnly(row.a, cell)).length,
			0
		)
	);
	// The rows and columns drawn: those that keep a cell, the columns as one run.
	const grid = $derived(
		gridFamilies
			? data.grid
			: data.grid
					.map((row) => ({ ...row, cells: row.cells.filter((cell) => !familiesOnly(row.a, cell)) }))
					.filter((row) => row.cells.length)
	);
	const columns = $derived.by(() => {
		if (gridFamilies) return data.columns;
		const used = grid.flatMap((row) => row.cells.map((cell) => cell.b));
		const low = Math.min(...used);
		const high = Math.max(...used);
		return data.columns.filter((b) => b >= low && b <= high);
	});
	// The cell of the selected numbers of terms, to tell whether it takes solutions.
	const selectedCell = $derived(
		data.shape
			? data.grid
					.find((row) => row.a === data.shape?.[0])
					?.cells.find((cell) => cell.b === data.shape?.[1])
			: undefined
	);
	const solutions = (count: number) =>
		count
			? `${count.toLocaleString('en-US')} verified ${count === 1 ? 'solution' : 'solutions'}`
			: 'No solution yet';
	// What the readout beside the grid shows: the cell under the pointer, with a
	// line on why it is listed when the picked powers alone do not allow that
	// shape, and otherwise the selection (typeset by the server).
	// The term cap of a cell, as a sentence, or ''.
	// A cap on fewer powers than the picked ones reaches the cell because its
	// solutions hold for those powers too; the family gives none of the cell's.
	const fromFewer = (entry: { exponents: string }) =>
		entry.exponents.split(',').length < data.picked.length;
	const capNote = (a: number, b: number) => {
		const [entry] = capsOfSelection(data.picked, a, b, data.signed);
		if (!entry) return '';
		const below = `new ones are taken only with all terms below ${entry.cap.toLocaleString('en-US')}`;
		return fromFewer(entry)
			? `. Solutions here also hold for k = ${writeEntries(storedEntries(entry.exponents))}, where a parametric family gives infinitely many; ${below}`
			: `. A parametric family gives infinitely many; ${below}`;
	};
	const readout = $derived.by(() => {
		if (!hovered || !renderTex) {
			return {
				tex: data.readout,
				count:
					(selectedCell && !selectedCell.within && !data.total
						? 'Takes no solutions; parameterizations only'
						: solutions(data.total)) +
					(data.shape && selectedCell?.within ? capNote(data.shape[0], data.shape[1]) : '')
			};
		}
		return {
			tex: renderTex(
				multigradeEquationTex(
					[hovered.a, hovered.b],
					hovered.sets.length >= 1 && hovered.sets.length <= 3
						? hovered.sets
						: [data.picked.join(',')]
				)
			),
			count:
				(hovered.count || hovered.within
					? solutions(hovered.count)
					: 'Takes no solutions; parameterizations only') +
				(hovered.within
					? capNote(hovered.a, hovered.b)
					: !hovered.count
						? ''
						: hovered.closed
							? '. Closed: no new solutions are taken for these numbers of terms; these were found before the limits changed on 31 December 2026.'
							: `. Listed because ${hovered.count === 1 ? 'it also holds' : 'they also hold'} for further powers, which allow this many terms.`)
		};
	});

	// The powers of a row, the largest included, with the signed ones marked.
	function powersOf(row: PageData['rows'][number]) {
		const lower = parseAlso(row.also).filter((entry) => entry.exponent !== row.exponent);
		return [...lower, { exponent: row.exponent, signed: false }];
	}

	// The terms of a row with the one choice of signs under which its signed
	// powers hold, in the order the identity is written: a negative term is
	// shown in brackets, (−1)^k. Rows without signed powers are left as they are.
	function withSigns(
		row: PageData['rows'][number],
		identity: { left: string[]; right: string[] }
	): { left: string[]; right: string[] } {
		if (!row.signed_terms) return identity;
		const sides = (JSON.parse(row.signed_terms) as string[][]).map((side) => side.map(String));
		const size = (term: string) => term.replace('-', '');
		const key = (terms: string[]) => terms.map(size).sort().join(',');
		const [first, second] = key(sides[0]) === key(identity.left) ? sides : [sides[1], sides[0]];
		const place = (terms: string[], pool: string[]) => {
			const left = [...pool];
			return terms.map((term) => {
				const at = left.findIndex((value) => size(value) === term);
				return at < 0 ? term : left.splice(at, 1)[0];
			});
		};
		const placed = { left: place(identity.left, first), right: place(identity.right, second) };
		// Changing every sign keeps the odd powers equal: written so that the
		// first term is positive.
		if (!placed.left[0]?.startsWith('-')) return placed;
		const flip = (term: string) => (term.startsWith('-') ? term.slice(1) : `-${term}`);
		return { left: placed.left.map(flip), right: placed.right.map(flip) };
	}
	const shown = (term: string) => (term.startsWith('-') ? `(−${term.slice(1)})` : term);

	const pages = $derived(Math.ceil(data.total / data.pageSize));
	// What a search engine shows for the page. The full list is described by the
	// names people search for: multigrade equations, the Prouhet–Tarry–Escott
	// problem and its ideal solutions.
	const ADDRESS = 'https://powersums.jorisperrenet.com/multigrade/';
	const canonical = $derived(
		data.indexable
			? `${ADDRESS}?k=${data.picked.join(',')}${data.shape ? `&shape=${data.shape.join(',')}` : ''}`
			: ADDRESS
	);
	const title = $derived(
		data.picked.length
			? `Multigrades for k = ${data.picked.join(', ')}${data.shape ? ` with ${data.shape[0]} against ${data.shape[1]} terms` : ''}${data.signed ? ', signed terms' : ''} | Equal Sums of Like Powers`
			: 'Multigrade Equations and Prouhet–Tarry–Escott Solutions'
	);
	const description = $derived(
		data.picked.length
			? `${data.total.toLocaleString('en-US')} verified multigrade equations: equal sums of like powers that hold for k = ${data.picked.join(', ')} at once${data.shape ? `, with ${data.shape[0]} against ${data.shape[1]} terms` : ''}.`
			: `${data.total.toLocaleString('en-US')} verified multigrade equations: equal sums of like powers that hold for several exponents at once, with ideal solutions of the Prouhet–Tarry–Escott problem. Filter by powers and numbers of terms.`
	);
	const structuredData = $derived(
		`<script type="application/ld+json">${JSON.stringify({
			'@context': 'https://schema.org',
			'@graph': [
				{
					'@type': 'CollectionPage',
					name: 'Multigrade equations',
					description,
					url: ADDRESS,
					isPartOf: {
						'@type': 'WebSite',
						name: 'Equal Sums of Powers',
						url: 'https://powersums.jorisperrenet.com/'
					},
					about: [
						'Multigrade equation',
						'Prouhet–Tarry–Escott problem',
						'Equal sums of like powers'
					]
				},
				{
					'@type': 'BreadcrumbList',
					itemListElement: [
						{
							'@type': 'ListItem',
							position: 1,
							name: 'Equal Sums of Powers',
							item: 'https://powersums.jorisperrenet.com/'
						},
						{ '@type': 'ListItem', position: 2, name: 'Multigrade equations', item: ADDRESS }
					]
				}
			]
		}).replaceAll('<', '\\u003c')}</${'script'}>`
	);
</script>

<svelte:head>
	<title>{title}</title>
	<meta name="description" content={description} />
	<link rel="canonical" href={canonical} />
	<!-- The full list and the systems the archive has solutions of are pages of
	     their own; any other selection is a view of the list. -->
	<meta
		name="robots"
		content={data.indexable || (!data.picked.length && data.page === 1 && !data.largestFirst)
			? 'index,follow'
			: 'noindex,follow'}
	/>
	<meta property="og:title" content={title} />
	<meta property="og:description" content={description} />
	<meta property="og:site_name" content="Equal Sums of Powers" />
	<meta property="og:url" content={canonical} />
	<meta property="og:image" content="https://powersums.jorisperrenet.com/powers-preview.png" />
	<meta property="og:image:width" content="1200" />
	<meta property="og:image:height" content="630" />
	<!-- eslint-disable-next-line svelte/no-at-html-tags -- JSON written by this page -->
	{@html structuredData}
</svelte:head>

<!-- The structured data is JSON written by this page. The picker and the grid link to every combination of powers and shapes. The
     links are marked nofollow so that crawlers do not walk through all of them.
     Their addresses are built by href() above, on resolve().
     The typeset equation is HTML from KaTeX. -->
<!-- eslint-disable svelte/no-navigation-without-resolve, svelte/no-at-html-tags -->

<div class="min-h-screen bg-[#f5f5f2] text-[#202020]">
	<SiteHeader active="archive">
		<PowerStrip powers={data.powers} current="multigrade" />
		<nav class="border-t border-[#ddd] bg-white" aria-label="Powers and numbers of terms">
			<div class="mx-auto max-w-6xl px-4 py-2 text-sm sm:px-6">
				<p class="mb-1.5 flex flex-wrap items-baseline gap-x-4 text-[13px] text-[#555]">
					Pick the powers a solution must hold for.
					<a
						href={href(data.picked, data.shape, 1, data.largestFirst, !data.signed)}
						data-sveltekit-noscroll
						rel="nofollow"
						role="switch"
						aria-checked={data.signed}
						class="inline-flex items-center gap-1.5 text-[#0645ad] hover:underline"
						><span
							class={[
								'inline-block h-3 w-3 border border-[#777]',
								data.signed ? 'bg-[#202020]' : 'bg-white'
							]}
							aria-hidden="true"
						></span>Signed terms</a
					>
					{#if data.signed}<span
							>Odd powers may also hold with some terms negative, as in (−1)<sup>k</sup>.</span
						>{/if}
				</p>
				<div class="flex flex-wrap pt-px pl-px">
					{#each data.counts as { power, count } (power)}
						{@const on = data.picked.includes(power)}
						{@const off = !on && count === 0}
						<a
							{...link(toggled(power))}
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
				{:else if grid.length}
					<div class="mt-2 flex flex-wrap items-start gap-x-8 gap-y-2">
						<!-- The grid takes the width it needs at full cell size, or all the room
						     there is; the cells then size themselves (layout.css). -->
						<div
							class="max-w-full overflow-x-auto"
							style={`width: min(100%, ${columns.length * matrixCell(columns.length) + MATRIX_SIDE}px)`}
						>
							<div
								class="category-matrix-fit"
								style={`--columns: ${columns.length}; --matrix-cell: ${matrixCell(columns.length)}px; min-width: ${columns.length * 11 + MATRIX_SIDE}px`}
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
											{#each columns as b (b)}<th class={b % 2 ? 'odd' : undefined}>{b}</th>{/each}
										</tr>
									</thead>
									<tbody>
										{#each grid as row (row.a)}
											<tr>
												<th class="side">{row.a}</th>
												{#each columns as b (b)}
													{@const cell = row.cells.find((other) => other.b === b)}
													{@const grade =
														data.gridGrades?.[`${Math.min(row.a, b)},${Math.max(row.a, b)}`]}
													{#if !cell}
														<td></td>
													{:else if cell.count}
														{@const current = data.shape?.[0] === row.a && data.shape?.[1] === b}
														<td
															class={['has', !cell.within && 'beyond', cell.closed && 'closed']}
															onmouseenter={() => (hovered = { a: row.a, ...cell })}
														>
															<a
																{...link(data.picked, current ? null : [row.a, b])}
																data-sveltekit-noscroll
																rel="nofollow"
																aria-current={current ? 'true' : undefined}
																aria-label={`${row.a} against ${b} terms: ${cell.count < 1000 ? cell.count : cell.count.toLocaleString('en-US')} verified${grade ? `, infinitely many known (${grade === 'family' ? 'parametric family' : 'elliptic curve'})` : ''}`}
																class={[
																	cell.within && tint(cell.count),
																	current && 'current',
																	cell.within && capNote(row.a, b) && 'starred',
																	grade
																]}
																data-length={shortCount(cell.count).length}
																>{shortCount(cell.count)}</a
															>
														</td>
													{:else}
														{@const current = data.shape?.[0] === row.a && data.shape?.[1] === b}
														<!-- Without a solution: a yellow cell where solutions are taken, a
														     grey dashed one where they are not and the cell is there only
														     for its parameterizations. -->
														<td
															class={['has', !cell.within && 'families-only']}
															onmouseenter={() => (hovered = { a: row.a, ...cell })}
															><a
																{...link(data.picked, current ? null : [row.a, b])}
																data-sveltekit-noscroll
																rel="nofollow"
																aria-current={current ? 'true' : undefined}
																aria-label={`${row.a} against ${b} terms: ${cell.within ? 'no solution yet' : 'takes no solutions'}${grade ? `, infinitely many known (${grade === 'family' ? 'parametric family' : 'elliptic curve'})` : ''}`}
																class={[
																	cell.within && 'empty',
																	current && 'current',
																	cell.within && capNote(row.a, b) && 'starred',
																	grade
																]}
															></a></td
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
							<p class="mt-1 text-xs text-[#666]">
								{#if data.signed}
									{@const odd = data.picked.filter((power) => power % 2 === 1).length}
									{@const even = data.picked.length - odd}
									Fewer than {2 * odd + 1} terms in all{even
										? `, or fewer than ${even} against ${even + 1},`
										: ''} is impossible (<a
										href={resolve(
											'/research/multigrade-fewest-terms-for-m-powers/#terms-with-signs'
										)}
										class="text-[#0645ad] hover:underline">proof</a
									>).
								{:else}
									Fewer than {data.picked.length} against {data.picked.length + 1} terms is impossible
									(<a
										href={resolve('/research/multigrade-fewest-terms-for-m-powers/')}
										class="text-[#0645ad] hover:underline">proof</a
									>).
								{/if}
							</p>
						</div>
					</div>
					{#if hiddenCells}
						<label class="mt-2 flex w-fit items-baseline gap-1.5 text-xs text-[#555]">
							<input
								type="checkbox"
								checked={gridFamilies}
								onchange={(event) => setGridFamilies(event.currentTarget.checked)}
							/>
							<span
								>Show parameterizations outside open categories
								<span class="text-[#777]">({hiddenCells})</span></span
							>
						</label>
					{/if}
				{/if}
			</div>
		</nav>
	</SiteHeader>

	<main class="mx-auto max-w-6xl px-4 py-4 sm:px-6 sm:py-9" use:hoverNotes>
		{#if data.notation}
			<section
				class="mb-4 border border-[#aaa] bg-white p-4 sm:mb-6 sm:p-6"
				aria-labelledby="notation-heading"
			>
				<h2 id="notation-heading" class="font-serif text-xl font-bold sm:text-2xl">
					Multigrades: one set of terms for several powers
				</h2>
				<div class="mt-3 max-w-3xl space-y-3 text-sm leading-6 text-[#333]">
					<dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2">
						<dt class="whitespace-nowrap">{@html data.notation.plainLabel}</dt>
						<dd>
							<span class="block overflow-x-auto overflow-y-hidden whitespace-nowrap"
								>{@html data.notation.plainEquation}</span
							>
							Equal sums of positive terms for every one of the powers, with
							{@html data.notation.aLeB}.
						</dd>
						<dt class="whitespace-nowrap">
							<i class="mr-1 text-[#777]">e.g.</i>{@html data.notation.signedLabel}
						</dt>
						<dd class="text-[#555]">
							<span class="block overflow-x-auto overflow-y-hidden whitespace-nowrap"
								>{@html data.notation.signedEquation}</span
							>
							The powers after the ± hold only once some terms get a minus sign, one choice of signs for
							all powers.
						</dd>
					</dl>
					<p>
						A solution for {@html data.notation.fewest} powers has at least
						{@html data.notation.fewest} terms on one side and {@html data.notation.fewestLonger} on the
						other (<a
							href={resolve('/research/multigrade-fewest-terms-for-m-powers/')}
							class="text-[#0645ad] hover:underline">proof</a
						>).
					</p>
				</div>
			</section>
		{/if}
		<h1
			class={data.heading
				? 'overflow-x-auto text-xl leading-8 whitespace-nowrap'
				: 'font-serif text-2xl font-bold'}
		>
			{#if data.heading}
				{@html data.heading}
			{:else if data.picked.length}
				Multigrades for k = {data.picked.join(', ')}
			{:else}
				Multigrade equations
			{/if}
		</h1>
		<p class="mt-1 mb-4 text-sm text-[#555]">
			{#if selectedCell && !selectedCell.within && !data.total}
				No solutions are taken for these numbers of terms.
			{:else if data.picked.length}
				{data.total.toLocaleString('en-US')}
				{data.total === 1 ? 'solution holds' : 'solutions hold'} for {data.picked.length === 1
					? 'this power and at least one more'
					: 'all of these powers'}.
				{#if selectedCell?.closed}
					These numbers of terms are closed: they take no new solutions, and the ones listed were
					found before the limits changed on 31 December 2026.
				{/if}
				{#each data.shape && selectedCell?.within ? capsOfSelection(data.picked, data.shape[0], data.shape[1], data.signed) : [] as capped (capped.exponents)}
					{fromFewer(capped)
						? 'These solutions also hold for k = '
						: 'A parametric family gives infinitely many solutions for k = '}{writeEntries(
						storedEntries(capped.exponents)
					)}{fromFewer(capped) ? ', where a parametric family gives infinitely many' : ''}; new ones
					are accepted only with all terms below {capped.cap.toLocaleString('en-US')}.
				{/each}
			{:else}
				A multigrade is one set of terms that gives equal sums for several powers at once; the ideal
				solutions of the Prouhet–Tarry–Escott problem are of this kind. Every solution on the site
				that holds for more than one power is listed here:
				{data.total.toLocaleString('en-US')} in all. Pick powers above to narrow the list, or read
				<a href={resolve('/research/multigrade-identities/')} class="text-[#0645ad] hover:underline"
					>the note on multigrade identities</a
				>.
			{/if}
		</p>
		<div class="mb-4">
			<Parameterizations
				families={data.parameterizations}
				subject={data.shape ? 'this system of equations' : 'these powers together'}
				prominent
				expanded={!data.rows.length}
			/>
		</div>
		{#if data.rows.length}
			<div class="relative overflow-x-auto border border-[#aaa] bg-white">
				<table class="w-full border-collapse text-sm" use:stickyHeader>
					<thead>
						<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold">Identity</th>
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
								>Holds for</th
							>
							<th class="min-w-40 border-r border-[#bbb] px-2 py-1.5 font-bold">Contributor</th>
							<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap">Date</th>
							<th
								class={[
									'px-2 py-1.5 font-bold',
									data.rows.some((row) => !row.path && (row.tool_text?.length ?? 0) > 16) &&
										'w-64 min-w-64'
								]}>Tools / sources</th
							>
						</tr>
					</thead>
					<tbody>
						{#each data.rows as row (row.id)}
							{@const identity = withSigns(
								row,
								normalizeIdentity(row.left_terms, row.right_terms, {
									exponent: row.exponent,
									left_count: row.left_count,
									right_count: row.right_count,
									format: 'equality'
								})
							)}
							<tr class="sol-row">
								<td
									class="identity sol-identity"
									title={`${identity.left.map((term) => `${shown(term)}^k`).join(' + ')} = ${identity.right
										.map((term) => `${shown(term)}^k`)
										.join(' + ')}`}
								>
									<div
										class="identity-line"
										role="button"
										tabindex="0"
										onclick={toggleIdentity}
										onkeydown={toggleIdentity}
									>
										{#each identity.left as term, i (i)}{i ? ' + ' : ''}{shown(term)}<sup
												><i>k</i></sup
											>{/each}{#each identity.right as term, i (i)}{i ? ' + ' : ''}{#if !i}<span
													class="sol-eq">=</span
												>{/if}{shown(term)}<sup><i>k</i></sup>{/each}
									</div>
								</td>
								<td class="sol-cell">
									{#each [splitPowers(powersOf(row))] as powers (powers)}
										k = {powers.plain.join(', ')}{#if powers.signed.length}<span
												class="whitespace-nowrap">; ±{powers.signed.join(', ')}</span
											>{/if}
									{/each}
								</td>
								<td class="sol-cell">{row.username}</td>
								<td class="sol-cell whitespace-nowrap"
									>{#if row.date_note}<span
											class="hover-note"
											role="button"
											tabindex="0"
											data-note={row.date_note}>{formatDate(row.created_at)}</span
										>{:else}{formatDate(row.created_at)}{/if}</td
								>
								<td class="sol-tools">
									{#if row.path}
										<a href={row.path} class="whitespace-nowrap text-[#0645ad] hover:underline"
											>({row.exponent}, {row.left_count}, {row.right_count})</a
										>
									{:else}
										<!-- As on the category pages: the tool or method in words, then
										     every reference as its number, with the title as a hover note. -->
										{#if row.tool_text}{row.tool_text}{/if}
										{#each row.resources as reference, index (reference.id)}
											<a
												href={resolve(`/references/#reference-${reference.id}`)}
												data-note={reference.role === 'tool'
													? reference.title
													: `Source: ${reference.title}`}
												class={[
													'hover-note cursor-pointer',
													index || row.tool_text ? 'ml-1' : '',
													reference.role === 'tool' ? 'text-[#0645ad]' : 'text-[#555]'
												]}>[{reference.number}]</a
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
				{data.total === 1 ? 'solution' : 'solutions'}, sorted by highest term,
				{data.largestFirst ? 'largest' : 'smallest'} first.
				{#if data.total > 1}
					<a
						href={href(data.picked, data.shape, 1, !data.largestFirst)}
						rel="nofollow"
						class="text-[#0645ad] hover:underline"
						>Show the {data.largestFirst ? 'smallest' : 'largest'} first</a
					>
				{/if}
			</p>
			{#if pages > 1}
				<nav
					class="mt-4 flex flex-wrap items-center justify-center gap-2 text-sm"
					aria-label="Result pages"
				>
					{#if data.page > 1}
						<a
							href={href(data.picked, data.shape, data.page - 1, data.largestFirst)}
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
								href={href(data.picked, data.shape, page, data.largestFirst)}
								class="border border-[#aaa] bg-white px-2 py-1 text-[#0645ad] hover:bg-[#f2f2ee] hover:underline"
								aria-label={`Page ${page}`}>{page}</a
							>
						{/if}
					{/each}
					{#if data.page < pages}
						<a
							href={href(data.picked, data.shape, data.page + 1, data.largestFirst)}
							class="text-[#0645ad] hover:underline">Next →</a
						>
					{/if}
				</nav>
			{/if}
		{:else}
			<p class="text-sm text-[#555]">
				{#if selectedCell && !selectedCell.within}
					The archive takes no solutions for these powers with {data.shape?.[0]} against
					{data.shape?.[1]} terms: it lists none and accepts no submissions for them.
					{#if data.parameterizations.length}Infinitely many are known, from the parameterizations
						above.{/if}
				{:else}
					No solution is listed yet that holds for these powers{data.shape
						? ` with ${data.shape[0]} against ${data.shape[1]} terms`
						: ''}.
				{/if}
			</p>
		{/if}
	</main>
</div>
