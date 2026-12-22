<script lang="ts">
	import { resolve } from '$app/paths';
	import { formatDate } from '$lib/dates';
	import { stickyHeader } from '$lib/sticky-header';

	let { data, form } = $props();

	type Category = (typeof data.categories)[number];

	let categoriesById = $derived(
		new Map(data.categories.map((category) => [category.id, category]))
	);
	let referenceNumbers = $derived(new Map(data.referenceIds.map((id, index) => [id, index + 1])));
	// The categories by power, for the form.
	let exponentGroups = $derived(
		Array.from(new Set(data.categories.map((category) => category.exponent)))
			.sort((left, right) => left - right)
			.map((exponent) => ({
				exponent,
				categories: data.categories.filter((category) => category.exponent === exponent)
			}))
	);
	// The first claim of each category carries the anchor a category page links to.
	let firstOfCategory = $derived(
		new Map(
			data.searchClaims
				.filter(
					(claim, index) =>
						data.searchClaims.findIndex((other) => other.category_id === claim.category_id) ===
						index
				)
				.map((claim) => [claim.id, `category-${claim.category_id}`])
		)
	);

	function categoryForId(id: string) {
		return categoriesById.get(id);
	}

	function notation(category: Category) {
		return (
			category.notation ?? `(${category.exponent}, ${category.left_count}, ${category.right_count})`
		);
	}

	function formatRadius(value: string) {
		return BigInt(value).toString();
	}

	function referenceNumber(id: number) {
		return referenceNumbers.get(id) ?? id;
	}

	function ordinal(value: number) {
		const remainder = value % 100;
		if (remainder >= 11 && remainder <= 13) return `${value}th`;
		return `${value}${['th', 'st', 'nd', 'rd'][value % 10] ?? 'th'}`;
	}
</script>

<svelte:head>
	<title>Search coverage for equal sums of like powers</title>
	<meta
		name="description"
		content="Reported search ranges for equal sums of like powers: which categories have been searched, how far, by whom and with which program. Contributor statements, not independently verified."
	/>
	<link rel="canonical" href="https://powersums.jorisperrenet.com/research/search-coverage/" />
	<meta name="robots" content="index,follow" />
	<meta property="og:title" content="Search coverage for equal sums of like powers" />
	<meta property="og:url" content="https://powersums.jorisperrenet.com/research/search-coverage/" />
	<meta property="og:site_name" content="Equal Sums of Powers" />
</svelte:head>

<!-- The research layout supplies the header and the page frame. -->
<p class="mb-3 text-sm">
	<a href={resolve('/research/')} class="text-[#0645ad] hover:underline">← Research</a>
</p>
<div class="flex flex-wrap items-end justify-between gap-3 border-b-2 border-[#555] pb-3">
	<div>
		<h1 class="font-serif text-3xl font-bold">Search Coverage</h1>
		<p class="mt-1 max-w-3xl text-sm leading-6 text-[#444]">
			Contributor-reported searches that found no additional identities up to the stated radius.
			These claims are not independently verified.
		</p>
	</div>
	<p class="text-sm text-[#555]">
		{data.searchClaims.length} search claims ·
		<a href="#report" class="text-[#0645ad] hover:underline">Report a completed search</a>
	</p>
</div>

{#if data.searchClaims.length}
	<div class="mt-4 overflow-x-auto border border-[#aaa] bg-white">
		<table class="w-full min-w-[1480px] border-collapse text-sm" use:stickyHeader>
			<thead>
				<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
					<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Category</th>
					<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Lower radius</th>
					<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Upper radius</th>
					<th class="w-28 min-w-28 border-r border-[#bbb] px-3 py-2 font-bold">Type</th>
					<th class="w-40 min-w-40 border-r border-[#bbb] px-3 py-2 font-bold">Researcher</th>
					<th class="w-64 min-w-64 border-r border-[#bbb] px-3 py-2 font-bold">Tools used</th>
					<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Date</th>
					<th class="w-[28rem] min-w-[28rem] px-3 py-2 font-bold">Notes</th>
				</tr>
			</thead>
			<tbody>
				{#each data.searchClaims as claim (claim.id)}
					{@const claimCategory = categoryForId(claim.category_id)}
					<tr
						id={firstOfCategory.get(claim.id)}
						class="scroll-mt-28 border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4] hover:bg-[#fffbdc]"
					>
						<td class="border-r border-[#ddd] px-3 py-3">
							<a href={data.categoryPaths[claim.category_id]} class="text-[#0645ad] hover:underline"
								>{claimCategory ? notation(claimCategory) : claim.category_id}</a
							>
						</td>
						<td class="border-r border-[#ddd] px-3 py-3 font-serif text-base">
							{formatRadius(claim.lower_radius)} ≤ {claimCategory?.format === 'target'
								? '|xᵢ|'
								: 'xᵢ'}
						</td>
						<td class="border-r border-[#ddd] px-3 py-3 font-serif text-base">
							{claimCategory?.format === 'target' ? '|xᵢ|' : 'xᵢ'} &lt; {formatRadius(
								claim.upper_radius
							)}
						</td>
						<td class="border-r border-[#ddd] px-3 py-3 capitalize">{claim.search_type}</td>
						<td class="border-r border-[#ddd] px-3 py-3">{claim.username}</td>
						<td class="border-r border-[#ddd] px-3 py-3">
							{#if claim.tool_reference_id}
								<a
									href={resolve(`/references/#reference-${claim.tool_reference_id}`)}
									class="text-[#0645ad] hover:underline"
									>[{referenceNumber(claim.tool_reference_id)}] {claim.tool_name}</a
								>
							{:else if claim.tool_url}
								<a
									href={claim.tool_url}
									target="_blank"
									rel="noreferrer"
									class="text-[#0645ad] hover:underline">{claim.tool_name} ↗</a
								>
							{:else}
								{claim.tool_name}
							{/if}
						</td>
						<td class="border-r border-[#ddd] px-3 py-3 whitespace-nowrap"
							>{formatDate(claim.created_at)}</td
						>
						<td class="px-3 py-3 leading-5">{claim.comment || '—'}</td>
					</tr>
				{/each}
			</tbody>
		</table>
	</div>
{:else}
	<p class="mt-4 border border-[#aaa] bg-white px-4 py-6 text-center text-sm">
		No search coverage has been reported yet.
	</p>
{/if}

<details
	id="report"
	class="mt-6 scroll-mt-16 border border-[#aaa] bg-white"
	open={form?.kind === 'claim' || data.preselect !== null}
>
	<summary class="cursor-pointer bg-[#e5e5e0] px-4 py-2.5 text-sm font-bold"
		>Report a completed search</summary
	>
	<form method="POST" action="?/claimSearch" class="border-t border-[#aaa] p-4 sm:p-5">
		<p class="mb-4 text-sm leading-6 text-[#444]">
			Use this to record the range a finished search covered, whether or not it found anything.
			Submit any new solutions with the contribute form first; this report states that the search
			found no others in the stated range. Please link to source code or a public tool where
			possible. Open methods make coverage claims easier to reproduce and extend.
		</p>
		<div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-5">
			<label class="block text-sm font-bold"
				>Category
				<select
					name="category"
					class="mt-1 block w-full border border-[#888] bg-white px-2 py-2 font-normal"
				>
					{#each exponentGroups as group (group.exponent)}
						<optgroup label={`${ordinal(group.exponent)} powers`}>
							{#each group.categories as category (category.id)}
								<option
									value={category.id}
									selected={category.id ===
										((form?.kind === 'claim' && 'categoryId' in form && form.categoryId) ||
											data.preselect)}>{notation(category)}</option
								>
							{/each}
						</optgroup>
					{/each}
				</select>
			</label>
			<label class="block text-sm font-bold"
				>Username
				<input
					name="username"
					value={form?.kind === 'claim' && 'username' in form ? form.username : ''}
					maxlength="32"
					required
					class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
				/>
			</label>
			<label class="block text-sm font-bold"
				>Lower radius
				<input
					name="lowerRadius"
					value={form?.kind === 'claim' && 'lowerRadius' in form ? form.lowerRadius : '0'}
					inputmode="numeric"
					placeholder="e.g. 0"
					maxlength="50"
					required
					class="mt-1 block w-full border border-[#888] px-2 py-2 font-mono font-normal"
				/>
			</label>
			<label class="block text-sm font-bold"
				>Upper radius
				<input
					name="upperRadius"
					value={form?.kind === 'claim' && 'upperRadius' in form ? form.upperRadius : ''}
					inputmode="numeric"
					placeholder="e.g. 30000"
					maxlength="50"
					required
					class="mt-1 block w-full border border-[#888] px-2 py-2 font-mono font-normal"
				/>
			</label>
			<label class="block text-sm font-bold"
				>Search type
				<select
					name="searchType"
					class="mt-1 block w-full border border-[#888] bg-white px-2 py-2 font-normal"
				>
					<option value="exhaustive">Exhaustive</option>
					<option value="partial">Targeted / partial</option>
				</select>
			</label>
		</div>
		<div class="mt-4 grid gap-4 sm:grid-cols-2">
			<label class="block text-sm font-bold"
				>Tool or program name
				<input
					name="toolName"
					value={form?.kind === 'claim' && 'toolName' in form ? form.toolName : ''}
					maxlength="80"
					required
					class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
				/>
			</label>
			<label class="block text-sm font-bold"
				>Tool or source-code link <span class="font-normal text-[#666]">(recommended)</span>
				<input
					name="toolUrl"
					list="known-references"
					value={form?.kind === 'claim' && 'toolUrl' in form ? form.toolUrl : ''}
					type="url"
					maxlength="300"
					placeholder="https://github.com/…"
					class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
				/>
			</label>
		</div>
		<label class="mt-4 block text-sm font-bold"
			>Method and notes <span class="font-normal text-[#666]">(optional, 500 characters)</span>
			<textarea
				name="comment"
				maxlength="500"
				rows="3"
				class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
				>{form?.kind === 'claim' && 'comment' in form ? form.comment : ''}</textarea
			>
		</label>
		<label class="absolute -left-[9999px]" aria-hidden="true"
			>Website<input name="claimWebsite" tabindex="-1" autocomplete="off" /></label
		>
		{#if form?.kind === 'claim' && form.message}
			<p
				class={form.success
					? 'mt-4 border border-[#7ba17b] bg-[#eef8ee] px-3 py-2 text-sm text-[#235a23]'
					: 'mt-4 border border-[#c78f8f] bg-[#fff0f0] px-3 py-2 text-sm text-[#8a2020]'}
				role="status"
			>
				{form.message}
			</p>
		{/if}
		<button
			type="submit"
			class="mt-4 border border-[#333] bg-[#e7e7e2] px-4 py-2 text-sm font-bold shadow-[inset_0_1px_white] hover:bg-[#d8d8d2]"
			>Publish search claim</button
		>
	</form>
</details>

<datalist id="known-references">
	{#each data.referenceLinks as reference (reference.url)}
		<option value={reference.url}>{reference.title}</option>
	{/each}
</datalist>
