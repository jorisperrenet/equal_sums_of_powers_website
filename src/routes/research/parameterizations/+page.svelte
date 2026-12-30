<script lang="ts">
	import { resolve } from '$app/paths';
	import { GRADE_ABOUT, GRADE_LABEL, shapeHtml, type Family } from '$lib/parameterization';

	let { data } = $props();

	const ordinal = (power: number) =>
		`${power}${power % 100 >= 11 && power % 100 <= 13 ? 'th' : (['th', 'st', 'nd', 'rd'][power % 10] ?? 'th')}`;

	// The shapes shown under a family: those of the picked power and number of
	// terms when a cell of the overview is picked, otherwise the first few.
	const SHAPES_SHOWN = 4;
	function shapesLine(family: Family) {
		const picked = data.picked;
		if (picked)
			return family.shapes
				.filter(
					(shape) =>
						shape.powers.includes(picked.k) &&
						!shape.signed?.includes(picked.k) &&
						shape.left + shape.right === picked.terms &&
						(!picked.sides || shape.left === picked.sides[0])
				)
				.map(shapeHtml)
				.join('; ');
		const more = family.shapes.length - SHAPES_SHOWN;
		return `${family.shapes.slice(0, SHAPES_SHOWN).map(shapeHtml).join('; ')}${
			more > 0 ? `; and ${more} more ${more === 1 ? 'shape' : 'shapes'}` : ''
		}`;
	}

	// One group per largest power, in rising order; one list when a cell of the
	// overview is picked, since a family for higher powers holds for it too.
	const groups = $derived.by(() => {
		if (data.picked)
			return data.families.length
				? [{ power: 0, label: 'Families found', families: data.families }]
				: [];
		const byPower: Record<number, Family[]> = {};
		for (const family of data.families) {
			const power = Math.max(...family.shapes.flatMap((shape) => shape.powers), 0);
			(byPower[power] ??= []).push(family);
		}
		return Object.entries(byPower)
			.map(([power, families]) => ({
				power: Number(power),
				label: `${ordinal(Number(power))} powers`,
				families
			}))
			.sort((a, b) => a.power - b.power);
	});
	const published = $derived(data.families.filter((family) => family.state === 'published'));

	// The overview: one letter per state, so that it does not rest on colour.
	const STATE = {
		family: { letter: 'A', label: 'a parametric family is known' },
		elliptic: { letter: 'B', label: 'only families on an elliptic curve are known' },
		known: { letter: 'C', label: 'solutions are known, but no family' },
		none: { letter: 'D', label: 'no solution is known' },
		excluded: {
			letter: 'F',
			label: 'none expected: fewer terms than the power, or three terms (Fermat)'
		}
	} as const;
	// A cell counts what is recorded and what follows from it ("family derived"
	// and the like, src/lib/server/parameterizations.ts): both show alike, and
	// the hover text says which.
	type Shown = keyof typeof STATE;
	const shown = (state: string) => state.split(' ')[0] as Shown;
	const about = (state: string) =>
		`${STATE[shown(state)].label}${
			state.endsWith('derived')
				? ' (it follows from recorded ones by splitting a term or adding a solution)'
				: ''
		}`;
	const columns = $derived(data.grid?.[0]?.cells.map((cell) => cell.r) ?? []);
</script>

<!-- Titles are HTML produced by the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->

<svelte:head>
	<title>Parameterizations — Equal Sums of Powers</title>
	<meta
		name="description"
		content="Infinite families of equal sums of like powers: polynomial identities and identities on conics, Pell equations and elliptic curves, each with its conditions, an example, credit and source."
	/>
	<link rel="canonical" href="https://powersums.jorisperrenet.com/research/parameterizations/" />
</svelte:head>

<div class="border-b-2 border-[#555] pb-3">
	<p class="text-sm">
		<a href={resolve('/research/')} class="text-[#0645ad] hover:underline">Research</a>
	</p>
	<h1 class="font-serif text-3xl font-bold">Parameterizations</h1>
	<p class="mt-1 max-w-3xl text-sm leading-6 text-[#444]">
		Infinite families of equal sums of like powers, all in one place. A
		<span class="family-grade family">{GRADE_LABEL.family}</span> is an identity in free parameters,
		or one that holds on a conic or a Pell equation; a family on an
		<span class="family-grade elliptic">{GRADE_LABEL.elliptic}</span> holds at the rational points
		of a curve of positive rank. Each family is a research page that editors can change, with its
		history kept, and it is shown with the categories and the lists of powers it gives solutions of.
		Currently
		{data.total ?? published.length} families.
	</p>
	<p class="mt-2 flex flex-wrap gap-x-4 gap-y-1 text-sm">
		{#each groups as group (group.power)}
			<a href="#power-{group.power}" class="text-[#0645ad] hover:underline">{group.label}</a>
		{/each}
		<a href={resolve('/research/parameterizations/submit/')} class="text-[#0645ad] hover:underline"
			>Add a parameterization</a
		>
	</p>
</div>

{#if data.grid?.length}
	<section class="mt-5" aria-labelledby="overview-heading">
		<h2 id="overview-heading" class="font-serif text-xl font-bold">
			What is known, by power and number of terms
		</h2>
		<p class="mt-1 max-w-3xl text-sm leading-6 text-[#444]">
			Rows are the power <i>k</i>, columns the total number of terms on the two sides of an equal
			sum of <i>k</i>-th powers. A cell is about all ways of dividing those terms over the two sides
			together: a family for one division says nothing about the others. A cell also counts what
			follows from recorded families and solutions by splitting a term into several or by adding
			another solution. Click a cell to see what is known for it. The figure follows the one in
			<a
				href="https://math.stackexchange.com/questions/5158923"
				class="text-[#0645ad] hover:underline">Vepir's question on Math.SE</a
			>.
		</p>
		<div class="mt-2 overflow-x-auto">
			<table class="bucket-grid" aria-describedby="overview-legend">
				<thead>
					<tr>
						<th scope="col"><span class="sr-only">Power</span>k \ terms</th>
						{#each columns as r (r)}<th scope="col">{r}</th>{/each}
					</tr>
				</thead>
				<tbody>
					{#each data.grid as row (row.k)}
						<tr>
							<th scope="row">{row.k}</th>
							{#each row.cells as cell (cell.r)}
								{@const current =
									data.picked?.k === row.k && data.picked?.terms === cell.r && !data.picked.sides}
								<td class={[shown(cell.state), current && 'current']}>
									<a
										href="{resolve(
											'/research/parameterizations/'
										)}?k={row.k}&terms={cell.r}#families"
										rel="nofollow"
										title={`k = ${row.k}, ${cell.r} terms: ${
											cell.count
												? `${cell.count} ${cell.count === 1 ? 'family' : 'families'}`
												: about(cell.state)
										}`}
										aria-label={`Power ${row.k}, ${cell.r} terms: ${about(cell.state)}${
											cell.count ? `, ${cell.count} recorded` : ''
										}`}>{STATE[shown(cell.state)].letter}</a
									>
								</td>
							{/each}
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
		<ul id="overview-legend" class="mt-2 flex flex-wrap gap-x-5 gap-y-1 text-xs text-[#444]">
			{#each Object.entries(STATE) as [state, { letter, label }] (state)}
				<li><span class={['bucket-key', state]}>{letter}</span> {label}</li>
			{/each}
		</ul>
	</section>
{/if}

<div id="families" class="scroll-mt-4">
	{#if data.picked && data.cell}
		{@const k = data.picked.k}
		{@const state = shown(data.cell.state)}
		<div class="mt-6 border border-[#888] bg-white px-3 py-2 text-sm leading-6">
			<p>
				<span class={['bucket-key', state]}>{STATE[state].letter}</span>
				<b>{ordinal(k)} powers with {data.picked.terms} terms in all:</b>
				{#if state === 'excluded' && data.picked.terms === 3}
					none expected. One power against two is Fermat's equation, which has no solution in
					positive whole numbers for powers above 2 (Wiles, 1995).
				{:else if state === 'excluded'}
					none expected. Lander, Parkin and Selfridge conjectured in 1967 that equal sums of
					<i>k</i>-th powers have at least <i>k</i> terms in all; no solution with fewer is known.
				{:else if state === 'none'}
					no solution is recorded for any way of dividing the terms over the two sides. Where the
					site has a category, none is known; where it has none, the site does not keep track.
				{:else if state === 'known'}
					solutions are known, but no family that gives infinitely many.
				{:else if data.families.length}
					{data.families.length}
					{data.families.length === 1 ? 'family is' : 'families are'} recorded, listed below. A family
					for several powers is listed when {ordinal(k)} powers are among them.
				{:else}
					no family is recorded with these numbers of terms, but one follows from a recorded family
					by splitting a term into several or by adding another solution. The page of a category
					below shows how.
				{/if}
			</p>
			{#if state !== 'excluded' || data.cell.divisions.some((division) => division.path)}
				<ul class="mt-1 flex flex-wrap gap-x-5 gap-y-1">
					{#each data.cell.divisions as division (division.left)}
						{@const label = shapeHtml({
							powers: [k],
							left: division.left,
							right: division.right
						})}
						<li>
							{#if division.path}
								<a href={resolve(division.path as '/')} class="text-[#0645ad] hover:underline"
									>{@html label}</a
								>{:else}{@html label}{/if}<span class="text-[#555]"
								>: {division.state === null
									? division.multigrade
										? 'solutions among the multigrades, no category here'
										: division.path
											? 'no solution known'
											: 'no category on this site, none recorded'
									: division.state === 'known'
										? 'solutions, no family'
										: division.state.startsWith('family')
											? `parametric family${division.state.endsWith('derived') ? ' (follows)' : ''}`
											: `family on an elliptic curve${division.state.endsWith('derived') ? ' (follows)' : ''}`}</span
							>
						</li>
					{/each}
				</ul>
			{/if}
			<p class="mt-1">
				<a
					href="{resolve('/research/parameterizations/')}#families"
					class="text-[#0645ad] hover:underline">Show all families</a
				>
			</p>
		</div>
	{:else if data.picked}
		<p class="mt-6 border border-[#888] bg-white px-3 py-2 text-sm">
			{data.families.length}
			{data.families.length === 1 ? 'family gives' : 'families give'} equal sums of {ordinal(
				data.picked.k
			)} powers with {data.picked.sides
				? `${data.picked.sides[0]} against ${data.picked.sides[1]} terms`
				: `${data.picked.terms} terms in all`}. A family for several powers is listed here when
			{ordinal(data.picked.k)} powers are among them.
			<a
				href="{resolve('/research/parameterizations/')}#families"
				class="text-[#0645ad] hover:underline">Show all families</a
			>
		</p>
	{/if}
</div>

{#each groups as group (group.power)}
	<section class="mt-6" id="power-{group.power}">
		<h2 class="border-b border-[#aaa] pb-1 font-serif text-xl font-bold">
			{group.label}
			<span class="text-sm font-normal text-[#555]">({group.families.length})</span>
		</h2>
		<ul class="mt-2 divide-y divide-[#ddd] border border-[#c9c9c4] bg-white text-sm leading-6">
			{#each group.families as family (family.id)}
				<li class="flex flex-wrap items-baseline gap-x-3 px-3 py-1.5">
					<span class="min-w-0 flex-1 basis-80">
						<a
							href={resolve(`/research/${family.slug}/`)}
							class="font-bold text-[#0645ad] hover:underline">{@html family.titleHtml}</a
						>
						<span class={['family-grade', family.grade]} title={GRADE_ABOUT[family.grade]}
							>{GRADE_LABEL[family.grade]}</span
						>
						{#if family.state !== 'published'}
							<span class="border border-[#8a6d1f] bg-[#fffaeb] px-1.5 text-xs text-[#7a5d12]"
								>{family.state}</span
							>
						{/if}
						<span class="block text-[#555]">{@html shapesLine(family)}</span>
					</span>
					{#if data.editor}
						<span class="flex gap-x-3 text-xs whitespace-nowrap">
							<a
								href="{resolve(`/research/${family.slug}/`)}edit/"
								class="text-[#0645ad] hover:underline">Edit text</a
							>
							<a
								href="{resolve(`/research/${family.slug}/`)}shapes/"
								class="text-[#0645ad] hover:underline">Grade and shapes</a
							>
						</span>
					{/if}
				</li>
			{/each}
		</ul>
	</section>
{:else}
	{#if !data.picked}
		<p class="mt-6 text-sm text-[#444]">No parameterization has been recorded yet.</p>
	{/if}
{/each}
