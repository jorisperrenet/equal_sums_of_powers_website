<script lang="ts">
	import { resolve } from '$app/paths';
	import { formatDate } from '$lib/dates';

	let { data } = $props();

	const GROUPS = [
		{ id: 0, label: 'General topics' },
		{ id: 4, label: 'Fourth powers' },
		{ id: 5, label: 'Fifth powers' },
		{ id: 6, label: 'Sixth powers' },
		{ id: 7, label: 'Seventh powers' },
		{ id: 8, label: 'Eighth powers' },
		{ id: 9, label: 'Ninth powers and higher' }
	];

	const byTitle = (a: { titleText: string }, b: { titleText: string }) =>
		a.titleText.localeCompare(b.titleText, 'en', { numeric: true });

	const groups = $derived(
		GROUPS.map((group) => ({
			...group,
			notes: data.posts
				.filter((post) => post.kind === 'note' && post.group === group.id)
				.toSorted(byTitle),
			problems: data.posts
				.filter((post) => post.kind === 'problem' && post.group === group.id)
				.toSorted(byTitle)
		})).filter((group) => group.notes.length || group.problems.length)
	);
	// The parameterizations per largest power, for the links to their list.
	const familyPowers = $derived(
		Object.entries(data.parameterizationPowers ?? {})
			.map(([power, count]) => ({ power: Number(power), count }))
			.sort((a, b) => a.power - b.power)
	);
	// A group of this page is one power; the last one is the ninth and higher.
	const familiesOfGroup = (id: number) =>
		familyPowers
			.filter(({ power }) => (id === 9 ? power >= 9 : power === id))
			.reduce((total, { count }) => total + count, 0);
	const news = $derived(data.posts.filter((post) => post.kind === 'news'));
	const problems = $derived(data.posts.filter((post) => post.kind === 'problem'));
	const openCount = $derived(
		problems.filter((post) => (post.problem_status ?? 'open') !== 'solved').length
	);

	const statusLabel: Record<string, string> = {
		open: 'Open',
		partial: 'Partly solved',
		solved: 'Solved'
	};
</script>

<!-- Titles and teasers are HTML produced by the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->

<svelte:head>
	<title>Research — Equal Sums of Powers</title>
	<meta
		name="description"
		content="What is known about equal sums of like powers: notes on the theory and open problems, grouped by power, with sources and credits."
	/>
	<link rel="canonical" href="https://powersums.jorisperrenet.com/research/" />
</svelte:head>

{#snippet badge(state: string)}
	{#if state !== 'published'}
		<span class="ml-1 border border-[#8a6d1f] bg-[#fffaeb] px-1.5 text-xs text-[#7a5d12]"
			>{state}</span
		>
	{/if}
{/snippet}

<div class="border-b-2 border-[#555] pb-3">
	<h1 class="font-serif text-3xl font-bold">Research</h1>
	<p class="mt-1 max-w-3xl text-sm leading-6 text-[#444]">
		What is known about equal sums of like powers, gathered in one place: notes on the theory and
		open problems, grouped by power. Notes summarise published work and discussions and credit their
		sources. Currently {data.posts.filter((post) => post.kind === 'note').length} notes and
		{openCount} open problems.
	</p>
	<p class="mt-2 flex flex-wrap gap-x-4 gap-y-1 text-sm">
		{#each groups as group (group.id)}
			<a href="#group-{group.id}" class="text-[#0645ad] hover:underline">{group.label}</a>
		{/each}
		{#if data.parameterizationCount}
			<a
				href={resolve('/research/parameterizations/')}
				class="font-bold text-[#0645ad] hover:underline">Parameterizations</a
			>
		{/if}
		<a href={resolve('/research/submit-problem/')} class="text-[#0645ad] hover:underline"
			>Submit an open problem</a
		>
	</p>
</div>

<a
	href={resolve('/research/search-coverage/')}
	class="group mt-5 flex flex-wrap items-center justify-between gap-x-6 gap-y-2 border border-[#888] bg-white px-4 py-3 hover:bg-[#f2f2ee]"
>
	<span>
		<span class="block font-serif text-xl font-bold text-[#202020]">Search coverage</span>
		<span class="block text-sm leading-6 text-[#444]">
			Which categories have been searched, how far, by whom and with which program. Report your own
			completed search there.
		</span>
	</span>
	<span class="site-button group-hover:bg-[#d8d8d2]">Open the table →</span>
</a>

{#if data.parameterizationCount}
	<!-- The way to the parameterizations: the whole list, or the families of one power. -->
	<section
		class="mt-3 border border-[#888] bg-white px-4 py-3"
		aria-labelledby="parameterizations-heading"
	>
		<div class="flex flex-wrap items-center justify-between gap-x-6 gap-y-2">
			<div>
				<h2 id="parameterizations-heading" class="font-serif text-xl font-bold">
					<a href={resolve('/research/parameterizations/')} class="text-[#202020] hover:underline"
						>Parameterizations</a
					>
				</h2>
				<p class="text-sm leading-6 text-[#444]">
					{data.parameterizationCount} infinite families of solutions: identities in free parameters and
					on conics, Pell equations and elliptic curves, each with the categories it gives solutions of.
				</p>
			</div>
			<a href={resolve('/research/parameterizations/')} class="site-button hover:bg-[#d8d8d2]"
				>Open the list →</a
			>
		</div>
		<p class="mt-2 flex flex-wrap items-center gap-x-2 gap-y-1.5 text-sm">
			<span class="text-xs font-bold tracking-wider text-[#555] uppercase">By power</span>
			{#each familyPowers as { power, count } (power)}
				<a
					href="{resolve('/research/parameterizations/')}#power-{power}"
					class="border border-[#b9b9b4] px-2 py-0.5 text-[#0645ad] hover:bg-[#f2f2ee]"
					>{power}<span class="ml-1 text-xs text-[#666]">{count}</span></a
				>
			{/each}
			<a
				href={resolve('/research/parameterizations/submit/')}
				class="ml-2 text-[#0645ad] hover:underline">Add a parameterization</a
			>
		</p>
	</section>
{/if}

{#if data.editor}
	<section
		class="mt-5 flex flex-wrap items-center gap-x-3 gap-y-2 border border-[#888] bg-white px-4 py-3"
		aria-label="Editor tools"
	>
		<span class="text-xs font-bold tracking-wider text-[#555] uppercase">Write</span>
		{#each [{ kind: 'note', label: 'New note' }, { kind: 'news', label: 'New news post' }, { kind: 'problem', label: 'New open problem' }] as item (item.kind)}
			<a
				href="{resolve('/research/new/')}?kind={item.kind}"
				class="border border-[#0645ad] bg-[#0645ad] px-3 py-1.5 text-sm font-bold text-white hover:bg-[#053a91]"
				>+ {item.label}</a
			>
		{/each}
		<span class="text-xs text-[#666]"
			>Signed in as {data.editor.name}. To change a page, open it and choose “Edit this page”.</span
		>
	</section>
{/if}

{#if news.length}
	<section
		class="mt-6 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:p-5"
		aria-labelledby="news-heading"
	>
		<h2 id="news-heading" class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">
			Latest news
		</h2>
		<ul class="mt-2 grid gap-x-8 gap-y-4 {news.length > 1 ? 'md:grid-cols-2' : ''}">
			{#each news.slice(0, 4) as post (post.slug)}
				<li class="min-w-0">
					<p class="text-xs text-[#666]">{formatDate(post.published_at ?? post.created_at)}</p>
					<a
						href={resolve(`/research/${post.slug}/`)}
						class="font-serif text-xl font-bold text-[#0645ad] hover:underline"
						>{@html post.titleHtml}</a
					>{@render badge(post.state)}
					<p class="mt-1 overflow-x-auto text-sm leading-6 text-[#333]">{@html post.excerpt}</p>
				</li>
			{/each}
		</ul>
	</section>
{/if}

<div class="mt-8 space-y-8">
	{#each groups as group (group.id)}
		<section aria-labelledby="group-{group.id}">
			<h2
				id="group-{group.id}"
				class="scroll-mt-4 border-b border-[#888] pb-1 font-serif text-2xl font-bold"
			>
				{group.label}
			</h2>
			{#if familiesOfGroup(group.id)}
				<p class="mt-2 text-sm">
					<a
						href="{resolve('/research/parameterizations/')}#power-{group.id}"
						class="font-bold text-[#0645ad] hover:underline"
						>{familiesOfGroup(group.id)} parameterizations for {group.label.toLowerCase()} →</a
					>
				</p>
			{/if}
			<div class="mt-3 grid gap-x-8 gap-y-5 md:grid-cols-2">
				<div class="min-w-0">
					<h3 class="text-xs font-bold tracking-wider text-[#555] uppercase">Notes</h3>
					{#if group.notes.length}
						<ul class="mt-2 space-y-3">
							{#each group.notes as post (post.slug)}
								<li>
									<a
										href={resolve(`/research/${post.slug}/`)}
										class="font-bold text-[#0645ad] hover:underline">{@html post.titleHtml}</a
									>{@render badge(post.state)}
									<p class="mt-0.5 text-sm leading-5 text-[#555]">{@html post.excerpt}</p>
									{#if post.open_problems > 0}
										<p class="mt-0.5 text-xs">
											<a
												href="{resolve(`/research/${post.slug}/`)}{post.has_open_index
													? '#open-questions'
													: ''}"
												class="text-[#7a5d12] hover:underline"
												>{post.open_problems} open
												{post.open_problems === 1 ? 'question' : 'questions'} stated in this note →</a
											>
										</p>
									{/if}
								</li>
							{/each}
						</ul>
					{:else}
						<p class="mt-2 text-sm text-[#666]">No note yet.</p>
					{/if}
				</div>
				<div class="min-w-0">
					<h3 class="text-xs font-bold tracking-wider text-[#555] uppercase">Open problems</h3>
					{#if group.problems.length}
						<ul class="mt-2 space-y-2 text-sm">
							{#each group.problems as post (post.slug)}
								<li>
									<a
										href={resolve(`/research/${post.slug}/`)}
										class="text-[#0645ad] hover:underline">{@html post.titleHtml}</a
									>{@render badge(post.state)}
									{#if (post.problem_status ?? 'open') !== 'open'}
										<span class="ml-1 border border-[#1d6b3a] px-1 text-xs text-[#1d6b3a]"
											>{statusLabel[post.problem_status ?? 'open']}</span
										>
									{/if}
									{#if post.submitted_by}
										<span class="text-xs text-[#666]">· {post.submitted_by}</span>
									{/if}
								</li>
							{/each}
						</ul>
					{:else}
						<p class="mt-2 text-sm text-[#666]">None posted.</p>
					{/if}
				</div>
			</div>
		</section>
	{/each}
	{#if !groups.length}
		<p class="border border-[#aaa] bg-white px-4 py-3 text-sm text-[#555]">
			Nothing has been published yet.
		</p>
	{/if}
</div>
