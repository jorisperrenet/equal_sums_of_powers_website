<script lang="ts">
	import { formatDate } from '$lib/dates';
	import { resolve } from '$app/paths';
	import { GRADE_ABOUT, GRADE_LABEL, shapeHtml } from '$lib/parameterization';

	let { data, form } = $props();

	const statusLabel: Record<string, string> = {
		open: 'Open',
		partial: 'Partly solved',
		solved: 'Solved'
	};
	const slug = $derived(data.post.slug);

	// The page's text is put into the server's response and is not part of the
	// page data (see src/hooks.server.ts). A page reached without a full load
	// would therefore be empty; research links ask for a full load, and this
	// reloads once in case one did not.
	$effect(() => {
		const body = document.querySelector('[data-research-body]');
		if (body && !body.children.length && sessionStorage.getItem('research-reload') !== slug) {
			sessionStorage.setItem('research-reload', slug);
			location.reload();
		}
	});

	// The section currently being read, to mark it in the table of contents:
	// the last heading that has passed the top of the window.
	let activeHeading = $state('');
	$effect(() => {
		const ids = data.headings.map((heading) => heading.id);
		if (ids.length < 2) return;
		const update = () => {
			let current = '';
			for (const id of ids) {
				const element = document.getElementById(id);
				if (element && element.getBoundingClientRect().top <= 96) current = id;
			}
			activeHeading = current;
		};
		update();
		window.addEventListener('scroll', update, { passive: true });
		return () => window.removeEventListener('scroll', update);
	});
	const pageUrl = $derived(`https://powersums.jorisperrenet.com/research/${slug}/`);
	// Article data and breadcrumbs for search engines. Names marked "(AI)" are
	// not people, so they are left out of the author list.
	const structuredData = $derived(
		`<script type="application/ld+json">${JSON.stringify({
			'@context': 'https://schema.org',
			'@graph': [
				{
					'@type': data.post.kind === 'news' ? 'NewsArticle' : 'ScholarlyArticle',
					headline: data.title.slice(0, 110),
					description: data.description,
					url: pageUrl,
					datePublished: data.post.published_at ?? data.post.created_at,
					dateModified: data.editedAt,
					inLanguage: 'en',
					isAccessibleForFree: true,
					author: data.contributors
						.filter((name) => !name.includes('(AI)'))
						.map((name) => ({ '@type': 'Person', name })),
					publisher: {
						'@type': 'Organization',
						name: 'Equal Sums of Powers',
						url: 'https://powersums.jorisperrenet.com/'
					},
					about: ['Equal sums of like powers', 'Diophantine equations', 'Number theory']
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
						{
							'@type': 'ListItem',
							position: 2,
							name: 'Research',
							item: 'https://powersums.jorisperrenet.com/research/'
						},
						{ '@type': 'ListItem', position: 3, name: data.title, item: pageUrl }
					]
				}
			]
		}).replace(/</g, '\\u003c')}</scr` + `ipt>`
	);
</script>

<!-- Titles, teasers and rendered Markdown are HTML produced by the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->

<svelte:head>
	<title>{data.title} — Equal Sums of Powers</title>
	<meta name="description" content={data.description} />
	{#if data.post.state === 'published'}
		<link rel="canonical" href={pageUrl} />
		<meta property="og:type" content="article" />
		<meta property="og:title" content={data.title} />
		<meta property="og:description" content={data.description} />
		<meta property="og:site_name" content="Equal Sums of Powers" />
		<meta property="og:url" content={pageUrl} />
		<meta property="og:image" content="https://powersums.jorisperrenet.com/powers-preview.png" />
		<meta name="twitter:card" content="summary" />
		{@html structuredData}
	{:else}
		<meta name="robots" content="noindex" />
	{/if}
</svelte:head>

<p class="text-sm">
	<a href={resolve('/research/')} class="text-[#0645ad] hover:underline">Research</a>
	<span class="text-[#777]">›</span>
	{#if data.parameterization}
		<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
			>Parameterizations</a
		>
	{:else}
		{data.kindLabel}
	{/if}
</p>

{#if data.post.state !== 'published'}
	<p class="mt-3 border border-[#8a6d1f] bg-[#fffaeb] px-3 py-2 text-sm text-[#5d4710]">
		{#if data.post.state === 'draft'}This is a draft. Only editors can see it.
		{:else}This submission is waiting for review. Only editors can see it.{/if}
	</p>
{/if}
{#if form?.message}
	<p class="mt-3 border border-[#a40000] bg-white px-3 py-2 text-sm text-[#a40000]" role="alert">
		{form.message}
	</p>
{/if}

<div class="mt-3 border-b-2 border-[#555] pb-3">
	<!-- eslint-disable-next-line svelte/no-at-html-tags -->
	<h1 class="font-serif text-3xl font-bold">{@html data.titleHtml}</h1>
	<p class="mt-1 flex flex-wrap gap-x-3 gap-y-1 text-sm text-[#555]">
		{#if data.post.kind === 'problem'}
			<span
				class="border px-1.5 text-xs {data.post.problem_status === 'solved'
					? 'border-[#1d6b3a] text-[#1d6b3a]'
					: 'border-[#8a6d1f] text-[#7a5d12]'}"
				>{statusLabel[data.post.problem_status ?? 'open']}</span
			>
			{#if data.post.submitted_by}<span>Asked by {data.post.submitted_by}</span>{/if}
		{/if}
		{#if data.post.kind === 'news'}
			<span>{formatDate(data.post.published_at ?? data.post.created_at)}</span>
		{/if}
		{#each data.categories as category (category.id)}
			<a
				href={resolve(
					`/${category.exponent}${['th', 'st', 'nd', 'rd'][category.exponent] ?? 'th'}-powers/${category.id}/`
				)}
				class="text-[#0645ad] hover:underline"
				>{category.notation ??
					`(${category.exponent}, ${category.left_count}, ${category.right_count})`}</a
			>
		{/each}
	</p>
	{#if data.parameterization}
		<!-- A parameterization: its kind, and where it lands with one solution each. -->
		<p class="mt-1 text-sm leading-6 text-[#444]">
			<span class={['family-grade', data.parameterization.grade]} style="margin-left: 0"
				>{GRADE_LABEL[data.parameterization.grade]}</span
			>
			{GRADE_ABOUT[data.parameterization.grade]}
		</p>
		{#snippet shapeList(shapes: NonNullable<typeof data.parameterization>['shapes'])}
			<ul class="mt-1 list-disc space-y-1 pl-5">
				{#each shapes as shape (`${shape.powers}|${shape.left}|${shape.right}`)}
					<li>
						{@html shapeHtml(shape)}{#each shape.categories as category (category.id)}
							·
							<a href={resolve(category.path as '/')} class="text-[#0645ad] hover:underline"
								>category page</a
							>{/each}{#if shape.exampleLeft.length}:
							<span class="font-mono text-[0.8rem] break-words"
								>{shape.exampleLeft.join(', ')} | {shape.exampleRight.join(', ')}</span
							>{/if}
						{#if shape.noteHtml}
							<div class="prose-research family-text family-here mt-1">
								{@html shape.noteHtml}
							</div>
						{/if}
					</li>
				{/each}
			</ul>
		{/snippet}
		{@const recurring = data.parameterization.shapes.filter((shape) => !shape.finite)}
		{@const isolated = data.parameterization.shapes.filter((shape) => shape.finite)}
		<div class="mt-2 text-sm leading-6">
			<p class="font-bold">Gives infinitely many solutions of</p>
			{@render shapeList(recurring)}
			{#if isolated.length}
				<!-- Reached where a term vanishes or cancels: a few solutions, no family
				     of them. These mark no cell of a grid and are in no list. -->
				<p class="mt-3 font-bold">
					Also gives finitely many solutions of
					<span class="font-normal text-[#555]"
						>(at particular values of the parameters only, where a term vanishes or cancels)</span
					>
				</p>
				{@render shapeList(isolated)}
			{/if}
		</div>
	{/if}
</div>

<!-- Headings and page text are HTML from the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->
{#snippet contentsList()}
	<ul class="mt-2 space-y-1">
		{#each data.headings as heading (heading.id)}
			<li class={heading.level > 2 ? 'pl-3' : ''}>
				<a
					href="#{heading.id}"
					aria-current={activeHeading === heading.id ? 'location' : undefined}
					class="block border-l-2 pl-2 hover:underline {activeHeading === heading.id
						? 'border-[#8a6d1f] font-bold text-[#202020]'
						: 'border-transparent text-[#0645ad]'}">{@html heading.html}</a
				>
			</li>
		{/each}
	</ul>
{/snippet}

<div class="mt-5 grid gap-8 lg:grid-cols-[minmax(0,1fr)_17rem]">
	<article class="min-w-0">
		{#if data.headings.length > 1}
			<!-- On narrow screens the sidebar comes after the text, so the contents are repeated here. -->
			<details class="mb-5 border border-[#aaa] bg-white p-3 text-sm lg:hidden" open>
				<summary class="cursor-pointer text-xs font-bold tracking-wider text-[#555] uppercase"
					>Contents ({data.headings.length} sections)</summary
				>
				<nav aria-label="Contents">{@render contentsList()}</nav>
			</details>
		{/if}
		<!-- The copy and export box is in the sidebar, which comes last on narrow screens. -->
		<p class="mb-5 flex flex-wrap gap-x-4 gap-y-1 text-sm lg:hidden print:hidden">
			<button
				type="button"
				data-copy-source="{resolve(`/research/${slug}/`)}source.md"
				class="cursor-pointer text-[#0645ad] hover:underline">Copy article</button
			>
			<a
				href="{resolve(`/research/${slug}/`)}source.md?download=1"
				download="{slug}.md"
				class="text-[#0645ad] hover:underline">Download .md</a
			>
		</p>
		<!-- eslint-disable-next-line svelte/no-at-html-tags -->
		<div class="prose-research" data-research-body>{@html '<!--research:html-->'}</div>

		{#if data.files.length}
			<section class="mt-8" aria-labelledby="files-heading">
				<h2 id="files-heading" class="text-xs font-bold tracking-wider text-[#555] uppercase">
					Code and files
				</h2>
				<ul class="mt-2 border border-[#aaa] bg-white text-sm">
					{#each data.files as file (file.id)}
						<li
							class="flex flex-wrap items-center gap-x-3 gap-y-1 border-b border-[#ddd] px-3 py-2 last:border-b-0"
						>
							<a
								href="{resolve(`/research/${slug}/`)}files/{file.id}"
								class="font-mono text-[#0645ad] hover:underline">{file.filename}</a
							>
							<span class="text-xs text-[#666]"
								>{file.size.toLocaleString('en')} characters · added by {file.author_name},
								{formatDate(file.created_at)}</span
							>
							{#if data.editor}
								<form method="POST" action="?/removeFile" class="ml-auto">
									<input type="hidden" name="id" value={file.id} />
									<button class="cursor-pointer text-xs text-[#a40000] hover:underline"
										>Remove</button
									>
								</form>
							{/if}
						</li>
					{/each}
				</ul>
				<p class="mt-1 text-xs text-[#666]">
					Files are shown as plain text and are never run by this site.
				</p>
			</section>
		{/if}

		{#if data.hasSources}
			<section class="mt-8" aria-labelledby="sources-heading">
				<h2 id="sources-heading" class="text-xs font-bold tracking-wider text-[#555] uppercase">
					Sources and credits
				</h2>
				<!-- eslint-disable-next-line svelte/no-at-html-tags -->
				<div class="prose-research mt-2">{@html '<!--research:sources-->'}</div>
			</section>
		{/if}
		{#if data.hasFurther}
			<section class="mt-8" aria-labelledby="further-heading">
				<h2 id="further-heading" class="text-xs font-bold tracking-wider text-[#555] uppercase">
					Further reading
				</h2>
				<!-- eslint-disable-next-line svelte/no-at-html-tags -->
				<div class="prose-research mt-2">{@html '<!--research:further-->'}</div>
			</section>
		{/if}
	</article>

	<!-- The sidebar stays in view while the text scrolls; it scrolls by itself when taller than the window. -->
	<aside
		class="min-w-0 space-y-5 text-sm lg:sticky lg:top-4 lg:max-h-[calc(100vh-2rem)] lg:self-start lg:overflow-y-auto"
	>
		{#if data.headings.length > 1}
			<nav aria-label="Contents" class="hidden border border-[#aaa] bg-white p-3 lg:block">
				<p class="text-xs font-bold tracking-wider text-[#555] uppercase">Contents</p>
				{@render contentsList()}
				<p class="mt-3 border-t border-[#ddd] pt-2">
					<a href="#top" class="text-[#0645ad] hover:underline">↑ Back to top</a>
				</p>
			</nav>
		{/if}
		{#if data.related.length}
			<nav aria-label="Related pages" class="border border-[#aaa] bg-white p-3">
				{#each [['note', 'Related notes'], ['problem', 'Related open problems'], ['news', 'Related news']] as [kind, label] (kind)}
					{@const items = data.related.filter((item) => item.kind === kind)}
					{#if items.length}
						<p class="mt-3 text-xs font-bold tracking-wider text-[#555] uppercase first:mt-0">
							{label}
						</p>
						<ul class="mt-1 space-y-1">
							{#each items as item (item.slug)}
								<li>
									<a
										href={resolve(`/research/${item.slug}/`)}
										class="text-[#0645ad] hover:underline">{@html item.titleHtml}</a
									>
								</li>
							{/each}
						</ul>
					{/if}
				{/each}
			</nav>
		{/if}
		<div class="border border-[#aaa] bg-white p-3">
			<p class="text-xs font-bold tracking-wider text-[#555] uppercase">About this page</p>
			<p class="mt-2">Written by {data.contributors.join(', ')}</p>
			<p class="mt-1 text-[#555]">Last edited {formatDate(data.editedAt)}</p>
			<p class="mt-2">
				<a href="{resolve(`/research/${slug}/`)}history/" class="text-[#0645ad] hover:underline"
					>History ({data.revisionCount}
					{data.revisionCount === 1 ? 'revision' : 'revisions'})</a
				>
			</p>
		</div>
		<div class="border border-[#aaa] bg-white p-3 print:hidden">
			<p class="text-xs font-bold tracking-wider text-[#555] uppercase">Copy or export</p>
			<p class="mt-1 text-xs text-[#666]">As Markdown, with the formulas in LaTeX.</p>
			<div class="mt-2 flex flex-wrap gap-2">
				<button
					type="button"
					data-copy-source="{resolve(`/research/${slug}/`)}source.md"
					class="cursor-pointer border border-[#777] bg-[#f5f5f2] px-2 py-1 hover:bg-[#e9e9e4]"
					>Copy article</button
				>
				<a
					href="{resolve(`/research/${slug}/`)}source.md?download=1"
					download="{slug}.md"
					class="border border-[#777] bg-[#f5f5f2] px-2 py-1 text-[#202020] hover:bg-[#e9e9e4]"
					>Download .md</a
				>
				<button
					type="button"
					onclick={() => window.print()}
					class="cursor-pointer border border-[#777] bg-[#f5f5f2] px-2 py-1 hover:bg-[#e9e9e4]"
					>Print / PDF</button
				>
			</div>
			<p class="mt-2 text-xs text-[#666]">
				To copy one section, use “copy” next to its heading. Selecting text and copying it also
				gives LaTeX.
			</p>
		</div>
		{#if data.editor}
			<div class="space-y-3 border border-[#8a6d1f] bg-[#fffaeb] p-3">
				<p class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">Editor tools</p>
				<p>
					<a
						href="{resolve(`/research/${slug}/`)}edit/"
						class="inline-block border border-[#0645ad] bg-[#0645ad] px-3 py-1.5 text-sm font-bold text-white hover:bg-[#053a91]"
						>Edit this page</a
					>
				</p>
				{#if data.post.kind === 'note'}
					<p>
						<a
							href="{resolve(`/research/${slug}/`)}shapes/"
							class="text-sm text-[#0645ad] hover:underline"
							>{data.parameterization ? 'Edit grade and shapes' : 'Make this a parameterization'}</a
						>
					</p>
				{/if}
				<form method="POST" action="?/state" class="flex flex-wrap gap-2">
					{#if data.post.state !== 'published'}
						<button
							name="state"
							value="published"
							class="cursor-pointer bg-[#202020] px-3 py-1 text-white"
							>{data.post.state === 'pending' ? 'Approve and publish' : 'Publish'}</button
						>
					{:else}
						<button name="state" value="draft" class="cursor-pointer border border-[#555] px-3 py-1"
							>Unpublish</button
						>
					{/if}
				</form>
				{#if data.post.kind === 'problem'}
					<form method="POST" action="?/status" class="flex flex-wrap items-center gap-2">
						<label for="problem-status">Status</label>
						<select
							id="problem-status"
							name="status"
							class="border border-[#999] bg-white px-1 py-0.5"
						>
							{#each Object.entries(statusLabel) as [value, label] (value)}
								<option {value} selected={value === (data.post.problem_status ?? 'open')}
									>{label}</option
								>
							{/each}
						</select>
						<button class="cursor-pointer border border-[#555] px-2 py-0.5">Set</button>
					</form>
				{/if}
				<form method="POST" action="?/upload" enctype="multipart/form-data" class="space-y-1">
					<label class="block" for="post-file">Attach a source file (text, up to 1 MB)</label>
					<input id="post-file" name="file" type="file" class="w-full text-xs" />
					<button class="cursor-pointer border border-[#555] px-2 py-0.5">Upload</button>
				</form>
			</div>
		{/if}
	</aside>
</div>
