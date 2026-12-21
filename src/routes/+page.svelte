<script lang="ts">
	import { browser } from '$app/environment';
	import { resolve } from '$app/paths';
	import { EQUAL_TERMS_FAMILY, formatFamilies } from '$lib/elliptic-family';
	import { categoryCondition } from '$lib/category-conditions';
	import { normalizeIdentity, type IdentityShape } from '$lib/identity';
	import { TARGET_COUNT, TARGET_MAX, TARGET_MIN, targetPossible } from '$lib/target-range';
	import { onMount, tick } from 'svelte';
	import 'katex/dist/katex.min.css';
	import { referenceTitleParts } from '$lib/reference-title';
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import { formatDate } from '$lib/dates';
	import { hoverNotes } from '$lib/hover-notes';
	import { stickyHeader } from '$lib/sticky-header';
	import { AUTO_CATEGORY } from '$lib/auto-category';
	import { formatAlso, parseAlso, signedForm } from '$lib/multigrade';
	import { parseStoredTerms } from '$lib/terms';

	type ArchiveHref =
		`/${string}/${string}/` | `/${string}/${string}/?${string}` | `/${string}/${string}/#${string}`;

	let { data, form } = $props();

	const examples = $derived(
		Object.fromEntries(
			data.categories.map((category) => [category.id, storedExample(category)])
		) as Record<string, string>
	);

	function initialCategory() {
		return (form && 'categoryId' in form && form.categoryId) || AUTO_CATEGORY;
	}

	function initialEquation() {
		return (form && 'equationInput' in form && form.equationInput) || '';
	}

	function initialUsername() {
		return form?.kind === 'identity' && 'username' in form ? String(form.username) : '';
	}

	function initiallyOpenContribution() {
		return form?.kind === 'identity';
	}

	// v2: the category now defaults to automatic detection.
	const contributionDraftKey = 'equal-sums-contribution-draft-v2';
	let selectedForForm = $state(initialCategory());
	let equation = $state(initialEquation());
	let username = $state(initialUsername());
	let resultToolName = $state('');
	let resultToolUrl = $state('');
	let contributionStorageReady = $state(false);
	let contributeOpen = $state(initiallyOpenContribution());
	let selectedCategory = $derived(
		data.categories.find((category) => category.id === data.selectedCategory)
	);
	let hasEqualTermsFamily = $derived(
		data.families.some((family) => family.k === EQUAL_TERMS_FAMILY)
	);
	let kFamilyCount = $derived(
		data.families.filter((family) => family.k !== EQUAL_TERMS_FAMILY).length
	);
	let exponentGroups = $derived(
		Array.from(new Set(data.categories.map((category) => category.exponent)))
			.sort((left, right) => left - right)
			.map((exponent) => {
				const lines = categoryLines(
					data.categories.filter((category) => category.exponent === exponent)
				);
				// The contribution forms list categories in the same order as the lines.
				const categories = lines.flatMap((line) => line.categories);
				// The tab opens the category with the most results, else the first listed.
				const landing = categories.reduce((best, category) =>
					Number(category.submission_count) > Number(best.submission_count) ? category : best
				);
				const total = categories.reduce(
					(sum, category) => sum + Number(category.submission_count),
					0
				);
				return { exponent, categories, landing, lines, total };
			})
	);
	let selectedExponentGroup = $derived(
		exponentGroups.find((group) => group.exponent === selectedCategory?.exponent)
	);
	let targetCoverage = $derived(
		new Map(data.targetCoverage.map((entry) => [Number(entry.n), Number(entry.solution_count)]))
	);
	let referenceNumbers = $derived(
		new Map(data.references.map((reference, index) => [reference.id, index + 1]))
	);
	let referenceTitles = $derived(
		new Map(data.references.map((reference) => [reference.id, reference.title]))
	);
	const targetValues = Array.from({ length: TARGET_COUNT }, (_, index) => index + TARGET_MIN);
	// In an integer-target category the first row of each N on the page gets the
	// anchor "n-<N>", which a click in the coverage table leads to.
	let targetAnchors = $derived(
		new Map(
			selectedCategory?.format === 'target'
				? data.submissions
						.filter(
							(submission, index) =>
								index === 0 || submission.right_terms !== data.submissions[index - 1].right_terms
						)
						.map((submission) => [
							submission.id,
							`n-${submission.right_terms.replace(/[[\]"]/g, '')}`
						])
				: []
		)
	);

	// A click on a value with solutions in the coverage table opens its page.
	function openTarget(event: MouseEvent) {
		const cell = (event.target as HTMLElement).closest<HTMLElement>('[data-covered]');
		if (cell)
			location.assign(`${data.categoryPaths[data.selectedCategory]}?n=${cell.textContent?.trim()}`);
	}

	// Columns take the width of what they hold, so that a table with short cells
	// needs no sideways scrolling. Only the tools column gets a fixed share, and
	// only on a page where some row names its tool (a tool link is shown with
	// its title, a described tool in words); source numbers such as [116] need none.
	function toolsWidth(rows: Array<{ tool_name: string | null; tool_reference_ids: number[] }>) {
		return rows.some(
			(row) => row.tool_reference_ids.length > 0 || (row.tool_name?.length ?? 0) > 16
		)
			? 'w-64 min-w-64'
			: '';
	}

	// The values of N that can have a solution in the selected category.
	let possibleTargets = $derived(
		selectedCategory
			? targetValues.filter((n) =>
					targetPossible(selectedCategory.exponent, selectedCategory.left_count, n)
				)
			: targetValues
	);
	let breadcrumbMarkup = $derived(
		`<script type="application/ld+json">${JSON.stringify(
			data.showRecent
				? {
						'@context': 'https://schema.org',
						'@graph': [
							{
								'@type': 'WebSite',
								name: 'Equal Sums of Powers',
								alternateName: 'Power Sums Archive',
								url: 'https://powersums.jorisperrenet.com/'
							},
							{
								'@type': 'BreadcrumbList',
								itemListElement: [
									{
										'@type': 'ListItem',
										position: 1,
										name: 'Equal Sums of Powers',
										item: data.canonicalUrl
									}
								]
							}
						]
					}
				: {
						'@context': 'https://schema.org',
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
								name: data.heading,
								item: data.canonicalUrl
							}
						]
					}
		).replace(/</g, '\\u003c')}</scr` +
			`ipt>` +
			// Each category is also a dataset with a CSV download (first page only).
			(data.showRecent || data.page !== 1 || data.familyFilter || data.sort === 'date'
				? ''
				: `<script type="application/ld+json">${JSON.stringify({
						'@context': 'https://schema.org',
						'@type': 'Dataset',
						name: data.heading,
						description: data.metaDescription,
						url: data.canonicalUrl,
						keywords: [
							'equal sums of like powers',
							'Diophantine equations',
							'number theory',
							data.heading
						],
						isAccessibleForFree: true,
						creator: { '@type': 'Person', name: 'Joris Perrenet' },
						includedInDataCatalog: {
							'@type': 'DataCatalog',
							name: 'Equal Sums of Powers',
							url: 'https://powersums.jorisperrenet.com/'
						},
						distribution: [
							{
								'@type': 'DataDownload',
								encodingFormat: 'text/csv',
								contentUrl: `https://powersums.jorisperrenet.com/export.csv?category=${data.selectedCategory}&sort=${data.sort}`
							}
						]
					}).replace(/</g, '\\u003c')}</scr` + `ipt>`)
	);

	onMount(async () => {
		try {
			const stored = localStorage.getItem(contributionDraftKey);
			if (stored) {
				const draft = JSON.parse(stored) as Partial<{
					category: string;
					username: string;
					equation: string;
					resultToolName: string;
					resultToolUrl: string;
				}>;
				if (
					draft.category &&
					(draft.category === AUTO_CATEGORY ||
						data.categories.some((category) => category.id === draft.category))
				) {
					selectedForForm = draft.category;
				}
				if (typeof draft.username === 'string') username = draft.username;
				if (typeof draft.equation === 'string') equation = draft.equation;
				if (typeof draft.resultToolName === 'string') resultToolName = draft.resultToolName;
				if (typeof draft.resultToolUrl === 'string') resultToolUrl = draft.resultToolUrl;
			}
		} catch {
			// Ignore unavailable storage and malformed drafts.
		} finally {
			contributionStorageReady = true;
		}

		if (location.hash === '#contribute' || form?.kind === 'identity') {
			contributeOpen = true;
			await tick();
			const status = document.getElementById('contribution-status');
			(status ?? document.getElementById('contribute'))?.scrollIntoView({
				block: status ? 'center' : 'start'
			});
		}
	});

	$effect(() => {
		if (!browser || !contributionStorageReady) return;
		try {
			localStorage.setItem(
				contributionDraftKey,
				JSON.stringify({
					category: selectedForForm,
					username,
					equation,
					resultToolName,
					resultToolUrl
				})
			);
		} catch {
			// The form remains usable when storage is blocked or full.
		}
	});

	async function openContributionForm(event: MouseEvent) {
		event.preventDefault();
		if (!data.showRecent) {
			location.assign(resolve('/#contribute'));
			return;
		}
		contributeOpen = true;
		await tick();
		history.pushState(null, '', '#contribute');
		document.getElementById('contribute')?.scrollIntoView({ behavior: 'smooth', block: 'start' });
	}

	function chooseCategory(event: Event) {
		selectedForForm = (event.currentTarget as HTMLSelectElement).value;
		equation = '';
	}

	function notation(category: (typeof data.categories)[number]) {
		return (
			category.notation ?? `(${category.exponent}, ${category.left_count}, ${category.right_count})`
		);
	}

	type Category = (typeof data.categories)[number];

	// One labelled line per kind of problem, so the chips can drop the exponent and
	// read "3 vs 5". Equal sums get one line per total term count.
	function categoryLines(categories: Category[]) {
		const byBalance = (left: Category, right: Category) => right.left_count - left.left_count;
		const targets = categories.filter((category) => category.format === 'target');
		const nearMisses = categories.filter((category) => category.format === 'near_miss');
		// A single power as a sum of n like powers gets its own line, fewest terms first.
		const oneTerm = categories
			.filter((category) => category.format === 'equality' && category.left_count === 1)
			.sort((left, right) => left.right_count - right.right_count);
		const equalities = categories.filter(
			(category) => category.format === 'equality' && category.left_count !== 1
		);
		const totals = Array.from(
			new Set(equalities.map((category) => category.left_count + category.right_count))
		).sort((left, right) => left - right);
		return [
			{ label: 'Integer targets', categories: targets },
			{ label: 'One power as a sum', categories: oneTerm },
			...totals.map((total) => ({
				label: `Equal sums, ${total} terms`,
				categories: equalities
					.filter((category) => category.left_count + category.right_count === total)
					.sort(byBalance)
			})),
			{ label: 'Near misses, ±1', categories: nearMisses.sort(byBalance) }
		].filter((line) => line.categories.length);
	}

	function shortNotation(category: Category) {
		const condition = categoryCondition(category.id);
		return category.format === 'target'
			? `${category.left_count} terms = N`
			: `${category.left_count} vs ${category.right_count}${condition ? `, ${condition.short}` : ''}`;
	}

	function categoryForId(id: string) {
		return data.categories.find((category) => category.id === id);
	}

	function isNegative(value: string | number) {
		return String(value).startsWith('-');
	}

	function absoluteTerm(value: string | number) {
		return isNegative(value) ? String(value).slice(1) : String(value);
	}

	function poweredTerms(terms: Array<string | number>, exponent: number) {
		return terms
			.map((term, index) => {
				const negative = isNegative(term);
				const sign = negative ? '-' : index === 0 ? '' : '+';
				return `${sign}${absoluteTerm(term)}^${exponent}`;
			})
			.join('');
	}

	function plainIdentity(leftTerms: string, rightTerms: string, category: IdentityShape) {
		const identity = normalizeIdentity(leftTerms, rightTerms, category);
		const left = poweredTerms(identity.left, category.exponent);
		if (category.format === 'target') return `${left} = ${identity.right[0]}`;
		const right = poweredTerms(identity.right, category.exponent);
		if (category.format === 'near_miss') {
			return `${left} = ${right}${Number(identity.residual) < 0 ? '-1' : '+1'}`;
		}
		return `${left} = ${right}`;
	}

	// The same identity as plain text, for search engines and screen readers:
	// with carets, and the bare terms, so that either way of typing it finds the row.
	function searchableIdentity(leftTerms: string, rightTerms: string, category: IdentityShape) {
		const identity = normalizeIdentity(leftTerms, rightTerms, category);
		const terms = [
			...identity.left.map(absoluteTerm),
			...(category.format === 'target' ? [] : identity.right.map(absoluteTerm))
		];
		return `${plainIdentity(leftTerms, rightTerms, category)
			.replace(/([+=-])/g, ' $1 ')
			.replace(/\^ - /g, '^-')
			.replace(/\s+/g, ' ')}; terms ${terms.join(', ')}`;
	}

	// Links within the selected category, keeping the family filter unless one is given.
	function categoryHref({
		page = 1,
		sort = data.sort === 'date' ? 'date' : null,
		family = data.familyFilter,
		also = currentAlso()
	}: {
		page?: number;
		sort?: 'date' | null;
		family?: string | null;
		also?: string | null;
	} = {}) {
		const parameters = [
			family ? `k=${encodeURIComponent(family)}` : '',
			also ? `also=${also}` : '',
			sort ? `sort=${sort}` : '',
			page > 1 ? `page=${page}` : ''
		].filter(Boolean);
		return `${data.categoryPaths[data.selectedCategory]}${parameters.length ? `?${parameters.join('&')}` : ''}`;
	}

	// The ?also= value of this view: the selected lower exponents, "all" for the
	// column alone, or nothing.
	function currentAlso() {
		return data.alsoFilter.length ? data.alsoFilter.join(',') : data.alsoShown ? 'all' : null;
	}

	// The link that switches one lower exponent on or off, keeping the others.
	function alsoToggleHref(token: string) {
		const selected = data.alsoFilter.includes(token)
			? data.alsoFilter.filter((other) => other !== token)
			: data.alsoOptions
					.map((option) => option.token)
					.filter((other) => other === token || data.alsoFilter.includes(other));
		return categoryHref({ also: selected.length ? selected.join(',') : null });
	}

	// "-405 + 140 + 307 = -372 + 43 + 371": the signs under which the j-th powers agree.
	// Worked out in the browser only, so that serving the page costs nothing extra.
	function signedNote(leftTerms: string, rightTerms: string, exponent: number) {
		const form = signedForm(parseStoredTerms(leftTerms), parseStoredTerms(rightTerms), exponent);
		if (!form) return '';
		const side = (terms: bigint[]) =>
			terms
				.map((term, index) => {
					const base = `${term < 0n ? -term : term}${exponent > 1 ? `^${exponent}` : ''}`;
					return index === 0
						? `${term < 0n ? '−' : ''}${base}`
						: `${term < 0n ? '−' : '+'} ${base}`;
				})
				.join(' ');
		return `With these signs: ${side(form.left)} = ${side(form.right)}`;
	}

	function resultPageHref(page: number) {
		return categoryHref({ page });
	}

	function paginationPages(current: number, total: number): Array<number | null> {
		if (total <= 9) return Array.from({ length: total }, (_, index) => index + 1);
		const pages = new Set([1, total, current - 2, current - 1, current, current + 1, current + 2]);
		const visible = [...pages].filter((page) => page >= 1 && page <= total).sort((a, b) => a - b);
		const result: Array<number | null> = [];
		for (const page of visible) {
			if (result.length && page - (result.at(-1) as number) > 1) result.push(null);
			result.push(page);
		}
		return result;
	}

	function formatRadius(value: string) {
		return BigInt(value).toString();
	}

	function ordinal(value: number) {
		const remainder = value % 100;
		if (remainder >= 11 && remainder <= 13) return `${value}th`;
		if (value % 10 === 1) return `${value}st`;
		if (value % 10 === 2) return `${value}nd`;
		if (value % 10 === 3) return `${value}rd`;
		return `${value}th`;
	}

	function referenceNumber(id: number) {
		return referenceNumbers.get(id) ?? id;
	}

	function referenceTitle(id: number) {
		return referenceTitles.get(id) ?? 'Reference';
	}

	function structuralExample(category: (typeof data.categories)[number]) {
		const left = Array.from({ length: category.left_count }, (_, index) => `a${index + 1}`).join(
			'+'
		);
		if (category.format === 'target') return `N=${left}`;
		const right = Array.from({ length: category.right_count }, (_, index) => `b${index + 1}`).join(
			'+'
		);
		return category.format === 'near_miss' ? `${left}=${right}±1` : `${left}=${right}`;
	}

	function storedExample(category: (typeof data.categories)[number]) {
		if (!category.example_left_terms || !category.example_right_terms) return '';
		const identity = normalizeIdentity(
			category.example_left_terms,
			category.example_right_terms,
			category
		);
		const compactSum = (values: string[]) =>
			values.map((value, index) => `${index && !isNegative(value) ? '+' : ''}${value}`).join('');
		if (category.format === 'target') return `${compactSum(identity.left)}=${identity.right[0]}`;
		if (category.format === 'near_miss') {
			return `${identity.left.join('+')}=${identity.right.join('+')}${Number(identity.residual) < 0 ? '-1' : '+1'}`;
		}
		return `${identity.left.join('+')}=${identity.right.join('+')}`;
	}
</script>

<!-- The tools column of a result row: the first tool reference with its title,
     then the row's other tool references and its sources as numbered links
     (the title is the tooltip), so that a row stays as tall as before. -->
{#snippet rowReferences(row: {
	tool_name: string | null;
	tool_reference_ids: number[];
	source_reference_ids: number[];
})}
	{#each row.tool_reference_ids as id, index (id)}
		{#if index === 0}
			<a href={resolve(`/references/#reference-${id}`)} class="text-[#0645ad] hover:underline"
				>[{referenceNumber(id)}]
				{#each referenceTitleParts(referenceTitle(id)) as part, at (at)}{#if part.kind === 'sup'}<sup
							>{part.text}</sup
						>{:else if part.kind === 'sub'}<sub>{part.text}</sub>{:else}{part.text}{/if}{/each}</a
			>
		{:else}
			<a
				href={resolve(`/references/#reference-${id}`)}
				title={referenceTitle(id)}
				class="ml-1 text-[#0645ad] hover:underline">[{referenceNumber(id)}]</a
			>
		{/if}
	{/each}
	{#if row.tool_reference_ids.length === 0 && row.tool_name}{row.tool_name}{/if}
	{#each row.source_reference_ids as id (id)}
		<a
			href={resolve(`/references/#reference-${id}`)}
			title={`Source: ${referenceTitle(id)}`}
			class="ml-1 text-[#555] hover:underline">[{referenceNumber(id)}]</a
		>
	{/each}
{/snippet}

<!-- Titles, teasers and rendered Markdown are HTML produced by the server-side renderer, which escapes user text. -->
<!-- eslint-disable svelte/no-at-html-tags -->

<svelte:head>
	<title>{data.metaTitle}</title>
	<meta name="description" content={data.metaDescription} />
	<link rel="canonical" href={data.canonicalUrl} />
	<meta name="robots" content={data.noindex ? 'noindex,follow' : 'index,follow'} />
	<meta property="og:title" content={data.metaTitle} />
	<meta property="og:description" content={data.metaDescription} />
	<meta property="og:site_name" content="Equal Sums of Powers" />
	<meta property="og:url" content={data.canonicalUrl} />
	<meta property="og:image" content="https://powersums.jorisperrenet.com/powers-preview.png" />
	<meta property="og:image:width" content="1200" />
	<meta property="og:image:height" content="630" />
	{@html breadcrumbMarkup}
</svelte:head>

<div class="min-h-screen bg-[#f5f5f2] text-[#202020]">
	<SiteHeader active="archive">
		{#snippet links()}
			<a
				href={data.showRecent ? '#contribute' : resolve('/#contribute')}
				onclick={openContributionForm}
				class="text-[#0645ad] hover:underline">Contribute a result</a
			>
		{/snippet}

		<nav class="border-t border-[#ddd] bg-[#ecece8]" aria-label="Power groups">
			<div class="mx-auto flex max-w-6xl flex-wrap items-center gap-x-3 gap-y-2 px-4 py-2 sm:px-6">
				<span class="text-[13px] text-[#555]">Power</span>
				<div class="flex border border-[#888] bg-white text-sm">
					{#each exponentGroups as group (group.exponent)}
						{@const current = !data.showRecent && group.exponent === selectedCategory?.exponent}
						<a
							href={data.categoryPaths[group.landing.id]}
							aria-current={current ? 'page' : undefined}
							aria-label={`${ordinal(group.exponent)} powers`}
							title={group.total
								? `${ordinal(group.exponent)} powers: ${group.total.toLocaleString('en-US')} verified results`
								: `${ordinal(group.exponent)} powers: no results yet. Find the first one.`}
							class={[
								'min-w-9 border-r border-[#ccc] px-2.5 py-1 text-center last:border-r-0',
								current
									? 'bg-[#e5e5e0] font-bold text-[#202020]'
									: group.total
										? 'text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
										: 'bg-[#fdf8ea] text-[#8a6508] hover:bg-[#f8efd3] hover:underline'
							]}>{group.exponent}</a
						>
					{/each}
				</div>
				<a
					href={resolve('/')}
					aria-current={data.showRecent ? 'page' : undefined}
					class={[
						'ml-auto text-sm whitespace-nowrap',
						data.showRecent ? 'font-bold text-[#202020]' : 'text-[#0645ad] hover:underline'
					]}
				>
					Recent results
				</a>
			</div>
		</nav>
		{#if !data.showRecent && selectedExponentGroup && selectedExponentGroup.categories.length > 1}
			<nav class="border-t border-[#ddd] bg-white" aria-label="Subproblems">
				<div class="mx-auto max-w-6xl space-y-1.5 px-4 py-2 text-sm sm:px-6">
					{#each selectedExponentGroup.lines as line (line.label)}
						<div class="flex flex-wrap items-baseline gap-x-2 gap-y-1.5">
							<span class="w-full text-[13px] text-[#555] sm:w-40 sm:shrink-0">{line.label}</span>
							{#each line.categories as category (category.id)}
								{@const count = Number(category.submission_count)}
								{@const current = category.id === data.selectedCategory}
								<a
									href={data.categoryPaths[category.id]}
									aria-current={current ? 'page' : undefined}
									title={count
										? `${notation(category)}: ${count.toLocaleString('en-US')} verified ${count === 1 ? 'identity' : 'identities'}`
										: `${notation(category)}: no identities yet. Find the first one.`}
									class={[
										'inline-flex items-baseline gap-1.5 border px-2 py-0.5',
										count ? 'border-solid' : 'border-dashed',
										current
											? 'border-[#555] bg-[#e5e5e0] font-bold text-[#202020]'
											: count
												? 'border-[#aaa] bg-white text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
												: 'border-[#b8860b] bg-[#fdf8ea] text-[#0645ad] hover:bg-[#f8efd3] hover:underline'
									]}
								>
									{shortNotation(category)}
									{#if count}
										<span class="text-xs font-normal text-[#666]"
											>{count.toLocaleString('en-US')}</span
										>
									{:else}
										<span class="text-xs font-normal text-[#8a6508] italic">open</span>
									{/if}
								</a>
							{/each}
						</div>
					{/each}
				</div>
			</nav>
		{/if}
	</SiteHeader>

	<main class="mx-auto max-w-6xl px-4 py-7 sm:px-6 sm:py-9" use:hoverNotes>
		{#if data.showRecent}
			<section
				class="mb-6 border border-[#aaa] bg-white p-5 sm:p-6"
				aria-labelledby="welcome-heading"
			>
				<h2 id="welcome-heading" class="font-serif text-2xl font-bold">
					Welcome to the archive of equal sums of like powers
				</h2>
				<div class="mt-3 grid gap-x-8 gap-y-5 md:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
					<div class="min-w-0 space-y-3 text-sm leading-6 text-[#333]">
						<p>
							This site collects known solutions of equal sums of like powers,
							<span class="whitespace-nowrap"
								><i>a</i><sub>1</sub><sup><i>k</i></sup> + <i>a</i><sub>2</sub><sup><i>k</i></sup> +
								… +
								<i>a<sub>m</sub></i><sup><i>k</i></sup></span
							>
							=
							<span class="whitespace-nowrap"
								><i>b</i><sub>1</sub><sup><i>k</i></sup> + <i>b</i><sub>2</sub><sup><i>k</i></sup> +
								… +
								<i>b<sub>n</sub></i><sup><i>k</i></sup></span
							>, together with near misses (±1) and sums hitting a fixed integer target. Every
							identity is checked with exact integer arithmetic before it is stored, and each is
							credited to its discoverer with the date and the method used.
						</p>
						<p>
							Choose a power in the bar above to browse its categories; dashed chips marked
							<i>open</i> have no known solution yet. Reported search ranges are listed under Search coverage;
							they are the contributors' own statements and are not independently verified. New solutions
							and completed searches can be added by anyone through the forms at the bottom of this page.
						</p>
						<p class="flex flex-wrap gap-x-4 gap-y-1">
							<a href="#notation-heading" class="text-[#0645ad] hover:underline">Notation</a>
							<a href={resolve('/references/')} class="text-[#0645ad] hover:underline">References</a
							>
							<a
								href="#contribute"
								onclick={openContributionForm}
								class="text-[#0645ad] hover:underline">Contribute a result</a
							>
							<a href="#search-coverage-heading" class="text-[#0645ad] hover:underline"
								>Search coverage</a
							>
						</p>
					</div>
					<div
						class="min-w-0 border-t border-[#ddd] pt-4 md:border-t-0 md:border-l md:pt-0 md:pl-6"
					>
						<h3 class="text-xs font-bold tracking-wider text-[#555] uppercase">What's new</h3>
						<ul class="mt-2 space-y-2 text-sm leading-6 text-[#333]">
							<li>
								<span class="font-bold">Dec 2026.</span>
								New category
								<a href={data.categoryPaths['3-3-n']} class="text-[#0645ad] hover:underline"
									>(3, 3; N)</a
								>, sums of three cubes. Identities that also hold for a lower exponent can be listed
								in every category, and the contribute form now finds the category itself.
							</li>
							<li>
								<span class="font-bold">Dec 2026.</span>
								First solution of
								<a href={data.categoryPaths['6-1-6']} class="text-[#0645ad] hover:underline"
									>(6, 1, 6)</a
								>, by John Pearson.
							</li>
							<li>
								<span class="font-bold">Dec 2026.</span>
								New categories
								<a href={data.categoryPaths['5-1-5']} class="text-[#0645ad] hover:underline"
									>(5, 1, 5)</a
								>, with all solutions below 10,007 from James Waldby's search, and
								<a href={data.categoryPaths['5-2-4']} class="text-[#0645ad] hover:underline"
									>(5, 2, 4)</a
								>.
							</li>
							<li>
								<span class="font-bold">Dec 2026.</span>
								New categories
								<a href={data.categoryPaths['5-1-4']} class="text-[#0645ad] hover:underline"
									>(5, 1, 4)</a
								>
								and
								<a href={data.categoryPaths['5-2-3']} class="text-[#0645ad] hover:underline"
									>(5, 2, 3)</a
								>, and a line per power for one power as a sum, up to the smallest solved case for
								9th to 13th powers.
							</li>
							<li>
								<span class="font-bold">Oct 2026.</span>
								New category
								<a
									href={data.categoryPaths['6-1-7-coprime-7']}
									class="text-[#0645ad] hover:underline">(6, 1, 7; 7 ∤ <i>a</i>)</a
								>: sixth powers, one versus seven terms, with the lone term not divisible by 7.
							</li>
							<li>
								<span class="font-bold">Oct 2026.</span>
								New open categories (6,&nbsp;1,&nbsp;5), (6,&nbsp;2,&nbsp;5) and (6,&nbsp;3,&nbsp;4),
								and for 11th powers with 13 terms, 12th powers with 14–16 terms and 13th powers with 16–18
								terms.
							</li>
						</ul>
					</div>
				</div>
			</section>

			<section
				class="mb-9 border-2 border-[#8a6d1f] bg-[#fffaeb] p-5 sm:p-6"
				aria-labelledby="news-heading"
			>
				<p class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">
					News · 4 December 2026
				</p>
				<h2 id="news-heading" class="mt-1 font-serif text-2xl font-bold">
					First known solution of (6, 1, 6)
				</h2>
				<div class="mt-3 overflow-x-auto">
					<p class="font-serif text-lg whitespace-nowrap">
						10874440<sup>6</sup> + 14329791<sup>6</sup> + 16860816<sup>6</sup> + 17333484<sup>6</sup
						>
						+ 21743400<sup>6</sup> + 31884216<sup>6</sup>
						<span class="px-1 font-sans font-bold">=</span> 32673727<sup>6</sup>
					</p>
				</div>
				<div class="mt-4 grid gap-x-8 gap-y-5 md:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
					<div class="min-w-0 space-y-2 text-sm leading-6 text-[#333]">
						<p>
							Found by <b>John Pearson</b>: the first sixth power known to be a sum of six positive
							sixth powers. For every other power from 4 to 8 such an identity had been known for
							decades (see the table); sixth powers were the only one missing.
						</p>
						<p>
							Jean-Charles Meyrignac's distributed search began in 1999; by 2002 it had found no
							solution with largest term below 730,000, as Resta and Meyrignac report. Pearson's
							largest term, 32,673,727, is about 45 times that. He wrote the search code with AI
							agents (Claude Fable 5.2).
						</p>
						<p class="flex flex-wrap gap-x-4 gap-y-1">
							<a href={data.categoryPaths['6-1-6']} class="text-[#0645ad] hover:underline"
								>Category (6, 1, 6)</a
							>
							<a
								data-sveltekit-reload
								href={resolve('/research/sixth-powers/')}
								class="text-[#0645ad] hover:underline">Note on sixth powers</a
							>
							<a
								data-sveltekit-reload
								href={resolve('/research/open-smaller-or-second-6-1-6/')}
								class="text-[#0645ad] hover:underline">Is it the smallest?</a
							>
							<a
								href="https://johnpphd.com/math"
								target="_blank"
								rel="noreferrer"
								class="text-[#0645ad] hover:underline">John Pearson ↗</a
							>
							<a
								href="https://math.stackexchange.com/questions/392857"
								target="_blank"
								rel="noreferrer"
								class="text-[#0645ad] hover:underline">Math.SE thread ↗</a
							>
							<a
								href="https://zenodo.org/records/24809896"
								target="_blank"
								rel="noreferrer"
								class="text-[#0645ad] hover:underline">Zenodo ↗</a
							>
						</p>
					</div>
					<div class="min-w-0">
						<table class="w-full border-collapse text-sm">
							<caption
								class="pb-1 text-left text-xs font-bold tracking-wider text-[#7a5d12] uppercase"
							>
								One <i class="normal-case">k</i>th power as a sum of
								<i class="normal-case">k</i>
							</caption>
							<thead>
								<tr class="border-b border-[#8a6d1f] text-left text-xs text-[#555]">
									<th class="py-1 pr-3 font-bold whitespace-nowrap">Case</th>
									<th class="py-1 pr-3 text-right font-bold whitespace-nowrap">Smallest known</th>
									<th class="py-1 font-bold">First found</th>
								</tr>
							</thead>
							<tbody>
								{#each [{ id: '4-1-4', base: '353', by: 'Norrie, 1911' }, { id: '5-1-5', base: '72', by: 'Lander, Parkin, Selfridge, 1967' }, { id: '6-1-6', base: '32,673,727', by: 'Pearson, 2026' }, { id: '7-1-7', base: '568', by: 'Dodrill, 1999' }, { id: '8-1-8', base: '1,409', by: 'Chase, 2000' }, { id: '9-1-9', base: 'open', by: '' }] as row (row.id)}
									<tr
										class="border-b border-[#e3d7b0] last:border-b-0 {row.id === '6-1-6'
											? 'bg-[#f6e9b8] font-bold'
											: ''}"
									>
										<td class="py-1 pr-3 whitespace-nowrap">
											<a href={data.categoryPaths[row.id]} class="text-[#0645ad] hover:underline"
												>({row.id.replaceAll('-', ', ')})</a
											>
										</td>
										<td class="py-1 pr-3 text-right whitespace-nowrap tabular-nums">
											{#if row.base === 'open'}<a
													data-sveltekit-reload
													href={resolve('/research/open-9-1-9/')}
													class="font-normal text-[#7a5d12] italic hover:underline">open</a
												>{:else}{row.base}<sup>{row.id[0]}</sup>{/if}
										</td>
										<td class="py-1 font-normal">{row.by}</td>
									</tr>
								{/each}
							</tbody>
						</table>
					</div>
				</div>
			</section>

			<section aria-labelledby="recent-heading">
				<div class="border-b-2 border-[#555] pb-3">
					<h1 id="recent-heading" class="font-serif text-3xl font-bold">Recent Results</h1>
				</div>
				<div class="mt-4 overflow-x-auto border border-[#aaa] bg-white">
					<table class="w-full border-collapse text-sm" use:stickyHeader>
						<thead>
							<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
									>Category</th
								>
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold">Identity</th>
								<th class="min-w-40 border-r border-[#bbb] px-2 py-1.5 font-bold">Contributor</th>
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap">Date</th>
								<th
									class={[
										'px-2 py-1.5 font-bold whitespace-nowrap',
										toolsWidth(data.recentResults)
									]}>Tools / sources</th
								>
							</tr>
						</thead>
						<tbody>
							{#each data.recentResults as result (result.id)}
								{@const identity = normalizeIdentity(result.left_terms, result.right_terms, result)}
								<tr class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4]">
									<td class="border-r border-[#ddd] px-2 py-2">
										<a
											href={data.categoryPaths[result.category_id]}
											class="text-[#0645ad] hover:underline"
										>
											{result.notation ??
												`(${result.exponent}, ${result.left_count}, ${result.right_count})`}
										</a>
									</td>
									<td
										class="border-r border-[#ddd] px-2 py-2 font-serif text-base whitespace-nowrap"
										title={plainIdentity(result.left_terms, result.right_terms, result)}
									>
										{#each identity.left as term, i (i)}
											{#if i}<span class="px-1">{isNegative(term) ? '−' : '+'}</span
												>{:else if isNegative(term)}−{/if}{absoluteTerm(term)}<sup
												>{result.exponent}</sup
											>
										{/each}
										<span class="px-2 font-sans font-bold">=</span>
										{#if result.format === 'near_miss'}
											{#each identity.right as term, i (i)}
												{#if i}<span class="px-1">+</span>{/if}{term}<sup>{result.exponent}</sup>
											{/each}
											<span class="px-1">{Number(identity.residual) < 0 ? '−' : '+'}</span>1
										{:else}
											{#each identity.right as term, i (i)}
												{#if i}<span class="px-1">+</span
													>{/if}{term}{#if result.format !== 'target'}<sup>{result.exponent}</sup
													>{/if}
											{/each}
										{/if}
										<span class="sr-only select-none"
											>({searchableIdentity(result.left_terms, result.right_terms, result)})</span
										>
									</td>
									<td class="border-r border-[#ddd] px-2 py-2">{result.username}</td>
									<td class="border-r border-[#ddd] px-2 py-2 whitespace-nowrap"
										>{#if result.date_note}<span
												class="hover-note"
												role="button"
												tabindex="0"
												data-note={result.date_note}>{formatDate(result.created_at)}</span
											>{:else}{formatDate(result.created_at)}{/if}</td
									>
									<td class="px-2 py-2 [overflow-wrap:anywhere]">
										{@render rowReferences(result)}
									</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</section>

			<section class="mt-10 border border-[#aaa] bg-white p-5" aria-labelledby="notation-heading">
				<h2 id="notation-heading" class="font-serif text-2xl font-bold">Notation</h2>
				<p class="mt-3 text-sm leading-6 text-[#333]">
					The archive uses compact labels for different equal-sum and near-miss problems. Every
					published identity is checked with exact integer arithmetic. Identities must be primitive,
					meaning their bases have no common factor greater than 1, except in the (<i>n</i>,
					<i>k</i>; <i>N</i>) case when <i>N</i> is nonzero. When <i>N</i> = 0, the primitive condition
					still applies.
				</p>
				<div class="mt-5 grid gap-5 md:grid-cols-3">
					<div>
						<h3 class="font-bold">Equal sums</h3>
						<div class="mt-2 overflow-x-auto">{@html data.notationFormulas.equalLabel}</div>
						<div class="mt-2 overflow-x-auto">{@html data.notationFormulas.equalEquation}</div>
						<p class="mt-2 text-xs text-[#555]">Search bounds:</p>
						<div class="overflow-x-auto">{@html data.notationFormulas.unsignedSearchBounds}</div>
					</div>
					<div>
						<h3 class="font-bold">Near misses</h3>
						<div class="mt-2 overflow-x-auto">{@html data.notationFormulas.nearMissLabel}</div>
						<div class="mt-2 overflow-x-auto">{@html data.notationFormulas.nearMissEquation}</div>
						<p class="mt-2 text-xs text-[#555]">Search bounds:</p>
						<div class="overflow-x-auto">{@html data.notationFormulas.unsignedSearchBounds}</div>
					</div>
					<div>
						<h3 class="font-bold">Integer targets</h3>
						<div class="mt-2">{@html data.notationFormulas.targetLabel}</div>
						<div class="mt-2">{@html data.notationFormulas.targetEquation}</div>
						<div>{@html data.notationFormulas.targetRange}</div>
						<p class="mt-2 text-xs text-[#555]">Search bounds:</p>
						<div>{@html data.notationFormulas.signedSearchBounds}</div>
					</div>
				</div>
				<p class="mt-4 text-sm text-[#555]">
					Categories with smaller <i>a</i> + <i>b</i> are listed first because they are generally more
					difficult.
				</p>
			</section>
		{:else}
			<section aria-labelledby="leaderboard-heading">
				<div class="border-b-2 border-[#555] pb-3">
					<div class="flex flex-wrap items-end justify-between gap-3">
						<div>
							<h1 id="leaderboard-heading" class="font-serif text-3xl font-bold">{data.heading}</h1>
							<p class="mt-1 text-sm text-[#555]">
								{data.selectedCount} machine-verified {selectedCategory?.format === 'target'
									? 'solutions'
									: 'identities'}{data.familyFilter
									? ` with ${formatFamilies(data.familyFilter)}`
									: ''}, ordered by {data.sort === 'n'
									? 'integer target'
									: data.sort === 'highest'
										? 'highest term'
										: 'discovery date'}.
							</p>
							{#if data.researchPosts.length}
								{@const notes = data.researchPosts.filter((post) => post.kind === 'note')}
								{@const problems = data.researchPosts.filter((post) => post.kind === 'problem')}
								<div class="mt-2 max-w-3xl space-y-1 text-sm leading-6 text-[#333]">
									{#if notes.length}
										<p>
											<span class="font-bold">Research notes:</span>
											{#each notes as post, index (post.slug)}{index ? ' · ' : ' '}<a
													data-sveltekit-reload
													href={resolve(`/research/${post.slug}/`)}
													class="text-[#0645ad] hover:underline">{@html post.titleHtml}</a
												>{/each}
										</p>
									{/if}
									{#if problems.length}
										<p>
											<span class="font-bold">Open problems:</span>
											{#each problems as post, index (post.slug)}{index ? ' · ' : ' '}<a
													data-sveltekit-reload
													href={resolve(`/research/${post.slug}/`)}
													class="text-[#0645ad] hover:underline">{@html post.titleHtml}</a
												>{/each}
										</p>
									{/if}
								</div>
							{/if}
							{#if categoryCondition(data.selectedCategory)?.about}
								<p class="mt-2 max-w-3xl text-sm leading-6 text-[#333]">
									{categoryCondition(data.selectedCategory)?.about}
								</p>
							{/if}
						</div>
						<div class="flex items-center gap-3 text-sm">
							<a
								href={resolve(
									`/export.csv?category=${data.selectedCategory}&sort=${data.sort}${data.familyFilter ? `&k=${encodeURIComponent(data.familyFilter)}` : ''}${data.alsoFilter.length ? `&also=${data.alsoFilter.join(',')}` : ''}`
								)}
								rel="nofollow"
								download
								data-sveltekit-reload
								class="border border-[#888] bg-white px-2 py-1 text-[#0645ad] hover:bg-[#f0f0ec] hover:underline"
								>Export CSV</a
							>
						</div>
					</div>
				</div>
				<nav class="mt-3 text-sm" aria-label="Result sorting">
					<span class="font-bold">Sort by:</span>
					<a
						href={resolve(categoryHref({ sort: null }) as ArchiveHref)}
						class={data.sort !== 'date'
							? 'ml-2 font-bold text-[#202020]'
							: 'ml-2 text-[#0645ad] hover:underline'}
						>{selectedCategory?.format === 'target' ? 'N' : 'Highest term'}</a
					>
					<span class="px-1 text-[#888]">|</span>
					<a
						href={resolve(categoryHref({ sort: 'date' }) as ArchiveHref)}
						rel="nofollow"
						class={data.sort === 'date'
							? 'font-bold text-[#202020]'
							: 'text-[#0645ad] hover:underline'}>Date</a
					>
				</nav>
				{#if data.alsoOptions.length}
					<nav
						class="mt-2 flex flex-wrap items-center gap-x-2 gap-y-1.5 text-sm"
						aria-label="Lower exponents"
					>
						<span
							class="hover-note font-bold"
							role="button"
							tabindex="0"
							data-note="Multigrade identities: the same terms also give equal sums for a lower exponent k. (±) means only after changing the signs of some terms. Select one or more to list those identities."
							>Also holds for:</span
						>
						{#each data.alsoOptions as option (option.token)}
							{@const selected = data.alsoFilter.includes(option.token)}
							<a
								href={resolve(alsoToggleHref(option.token) as ArchiveHref)}
								rel="nofollow"
								aria-current={selected ? 'true' : undefined}
								class={[
									'inline-flex items-baseline gap-1.5 border px-2 py-0.5',
									selected
										? 'border-[#555] bg-[#e5e5e0] font-bold text-[#202020]'
										: 'border-[#aaa] bg-white text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
								]}
								>{formatAlso(option)}
								<span class="text-xs font-normal text-[#666]"
									>{option.solution_count.toLocaleString('en-US')}</span
								></a
							>
						{/each}
						{#if data.alsoShown}
							<a
								href={resolve(categoryHref({ also: null }) as ArchiveHref)}
								class="text-[#0645ad] hover:underline">Clear</a
							>
						{:else}
							<a
								href={resolve(categoryHref({ also: 'all' }) as ArchiveHref)}
								rel="nofollow"
								class="text-[#0645ad] hover:underline">Show as a column</a
							>
						{/if}
					</nav>
				{/if}

				{#if selectedCategory?.format === 'target'}
					<div class="mt-4 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:p-5">
						<p class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">
							What this category contains
						</p>
						<p class="mt-2 text-sm leading-6">
							The integer target is restricted to <strong>{TARGET_MIN} ≤ N ≤ {TARGET_MAX}</strong>.
							{#if possibleTargets.length < targetValues.length}
								Three cubes never sum to a number of the form 9<i>m</i> + 4 or 9<i>m</i> + 5, and 0 has
								only cancelling representations, so those values are left out.
							{/if}
							{data.targetCoverage.length.toLocaleString('en-US')} of {possibleTargets.length.toLocaleString(
								'en-US'
							)}
							{possibleTargets.length < targetValues.length ? 'possible' : ''} target values currently
							have at least one result.
						</p>
						<details class="mt-3">
							<summary class="cursor-pointer text-sm font-bold text-[#0645ad] hover:underline"
								>Show the N coverage table</summary
							>
							<p class="mt-2 text-xs text-[#666]">
								Dark cells have at least one recorded solution; click one to go to its solutions.
							</p>
							<!-- svelte-ignore a11y_click_events_have_key_events, a11y_no_static_element_interactions -->
							<div
								onclick={openTarget}
								class="mt-2 grid max-h-[32rem] grid-cols-[repeat(10,minmax(0,1fr))] overflow-y-auto border border-[#bbb] text-center text-[10px] sm:grid-cols-[repeat(20,minmax(0,1fr))]"
							>
								{#each possibleTargets as n (n)}
									<div
										data-covered={targetCoverage.has(n) ? '' : undefined}
										title={targetCoverage.has(n)
											? `N=${n}: ${targetCoverage.get(n)} solution(s)`
											: `N=${n}: not found`}
										class={targetCoverage.has(n)
											? 'cursor-pointer border-r border-b border-[#bbb] bg-[#555] px-0.5 py-1 text-white hover:bg-[#222]'
											: 'border-r border-b border-[#ddd] bg-white px-0.5 py-1 text-[#777]'}
									>
										{n}
									</div>
								{/each}
							</div>
						</details>
					</div>
				{/if}

				{#if data.families.length}
					<div class="mt-4 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:p-5">
						<p class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">
							What this category contains
						</p>
						<p class="mt-2 text-sm leading-6">
							This category records only solutions in an elliptic-curve family: those with
							<strong>e = a + k³(b + c + d)</strong> for a rational <i>k</i>, after reordering the
							terms and choosing their signs, and those with two equal terms,
							<strong>2a⁴ + c⁴ + d⁴ = e⁴</strong>. Each lies on an elliptic curve that yields
							infinitely many more. For <i>k</i> = 1 this is the Jacobi–Madden equation (2008); the
							generalization to rational <i>k</i> and the equal-terms family date from 2026.
							{selectedCategory?.submission_count} solutions are recorded, for {kFamilyCount}
							values of <i>k</i>{#if hasEqualTermsFamily}&nbsp;and the family <i>a</i> =
								<i>b</i>{/if}.
						</p>
						<p class="mt-3 text-sm leading-6">
							For <i>k</i> = 1, only solutions with e &lt; 10<sup>30</sup> are listed, plus five
							larger ones published before October 2026. For every other <i>k</i> and for
							<i>a</i> = <i>b</i>, every known solution is listed, up to the site's limit of 100
							digits per term.
						</p>
						{#if data.familyFilter}
							<p class="mt-3 text-sm">
								Showing <strong>{formatFamilies(data.familyFilter)}</strong>.
								<a
									href={resolve(categoryHref({ family: null }) as ArchiveHref)}
									class="ml-1 text-[#0645ad] hover:underline">Show every family</a
								>
							</p>
						{/if}
						<details class="mt-3" open={data.familyFilter !== null}>
							<summary class="cursor-pointer text-sm font-bold text-[#0645ad] hover:underline"
								>Show the table of families</summary
							>
							<div class="mt-2 max-h-[32rem] overflow-auto border border-[#bbb]">
								<table class="w-full border-collapse text-sm">
									<thead>
										<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
											<th class="border-r border-[#bbb] px-2 py-1 font-bold">Family</th>
											<th class="border-r border-[#bbb] px-2 py-1 text-right font-bold"
												>Solutions</th
											>
											<th class="px-2 py-1 font-bold">Smallest e</th>
										</tr>
									</thead>
									<tbody>
										{#each data.families as family (family.k)}
											<tr class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4]">
												<td class="border-r border-[#ddd] px-2 py-1 whitespace-nowrap">
													{#if data.familyFilter === family.k}
														<strong>{formatFamilies(family.k)}</strong>
													{:else}
														<a
															href={resolve(categoryHref({ family: family.k }) as ArchiveHref)}
															class="text-[#0645ad] hover:underline">{formatFamilies(family.k)}</a
														>
													{/if}
												</td>
												<td class="border-r border-[#ddd] px-2 py-1 text-right"
													>{family.solution_count}</td
												>
												<td class="px-2 py-1 font-serif break-all">{family.smallest_e}</td>
											</tr>
										{/each}
									</tbody>
								</table>
							</div>
						</details>
					</div>
				{/if}

				{#if data.submissions.length}
					<div class="mt-4 overflow-x-auto border border-[#aaa] bg-white">
						<table class="w-full border-collapse text-sm" use:stickyHeader>
							<thead>
								<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
									<th class="border-r border-[#bbb] px-2 py-1.5 font-bold">Identity</th>
									{#if data.families.length}
										<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
											>Family</th
										>
									{/if}
									{#if data.alsoShown}
										<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
											>Also holds for</th
										>
									{/if}
									<th class="min-w-40 border-r border-[#bbb] px-2 py-1.5 font-bold">Contributor</th>
									<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
										>Date</th
									>
									<th
										class={[
											'px-2 py-1.5 font-bold whitespace-nowrap',
											toolsWidth(data.submissions)
										]}>Tools / sources</th
									>
								</tr>
							</thead>
							<tbody>
								{#each data.submissions as submission (submission.id)}
									{@const identity = normalizeIdentity(
										submission.left_terms,
										submission.right_terms,
										selectedCategory!
									)}
									<tr
										id={targetAnchors.get(submission.id)}
										class="scroll-mt-4 border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4] hover:bg-[#fffbdc]"
									>
										<td
											class="border-r border-[#ddd] px-2 py-2 font-serif text-base whitespace-nowrap"
											title={plainIdentity(
												submission.left_terms,
												submission.right_terms,
												selectedCategory!
											)}
										>
											{#each identity.left as term, i (i)}
												{#if i}
													<span class="px-1">{isNegative(term) ? '−' : '+'}</span>
												{:else if isNegative(term)}−{/if}{absoluteTerm(term)}<sup
													>{selectedCategory?.exponent}</sup
												>
											{/each}
											<span class="px-2 font-sans font-bold">=</span>
											{#if selectedCategory?.format === 'near_miss'}
												{#each identity.right as term, i (i)}
													{#if i}<span class="px-1">+</span>{/if}{term}<sup
														>{selectedCategory.exponent}</sup
													>
												{/each}
												<span class="px-1">{Number(identity.residual) < 0 ? '−' : '+'}</span>1
											{:else}
												{#each identity.right as term, i (i)}
													{#if i}<span class="px-1">+</span
														>{/if}{term}{#if selectedCategory?.format !== 'target'}<sup
															>{selectedCategory?.exponent}</sup
														>{/if}
												{/each}
											{/if}
											<span class="sr-only select-none"
												>({searchableIdentity(
													submission.left_terms,
													submission.right_terms,
													selectedCategory!
												)})</span
											>
										</td>
										{#if data.families.length}
											<td class="border-r border-[#ddd] px-2 py-2 whitespace-nowrap"
												>{submission.family_k ? formatFamilies(submission.family_k) : ''}</td
											>
										{/if}
										{#if data.alsoShown}
											<td class="border-r border-[#ddd] px-2 py-2">
												{#each parseAlso(submission.also_exponents) as also, index (also.exponent)}
													{index ? ', ' : ''}{#if also.signed}<span
															class="hover-note whitespace-nowrap"
															role="button"
															tabindex="0"
															data-note={browser
																? signedNote(
																		submission.left_terms,
																		submission.right_terms,
																		also.exponent
																	)
																: undefined}>{formatAlso(also)}</span
														>{:else}<span class="whitespace-nowrap">{formatAlso(also)}</span>{/if}
												{/each}
											</td>
										{/if}
										<td class="border-r border-[#ddd] px-2 py-2">{submission.username}</td>
										<td class="border-r border-[#ddd] px-2 py-2 whitespace-nowrap"
											>{#if submission.date_note}<span
													class="hover-note"
													role="button"
													tabindex="0"
													data-note={submission.date_note}>{formatDate(submission.created_at)}</span
												>{:else}{formatDate(submission.created_at)}{/if}</td
										>
										<td class="px-2 py-2 text-sm [overflow-wrap:anywhere]">
											{@render rowReferences(submission)}
										</td>
									</tr>
								{/each}
							</tbody>
						</table>
					</div>
					<p class="mt-2 text-xs text-[#666]">
						Sorted by {data.sort === 'n'
							? 'N'
							: data.sort === 'highest'
								? 'highest term, smallest first'
								: 'discovery date, newest first'}. Scroll horizontally on narrow screens.
					</p>
					{#if data.selectedCount > data.pageSize}
						{@const totalPages = Math.ceil(data.selectedCount / data.pageSize)}
						<nav
							class="mt-4 flex flex-wrap items-center justify-center gap-2 text-sm"
							aria-label="Result pages"
						>
							{#if data.page > 1}
								<a
									href={resolve(resultPageHref(data.page - 1) as ArchiveHref)}
									class="text-[#0645ad] hover:underline">← Previous</a
								>
							{/if}
							{#each paginationPages(data.page, totalPages) as page, index (`${page}-${index}`)}
								{#if page === null}
									<span class="px-1 text-[#777]" aria-hidden="true">…</span>
								{:else if page === data.page}
									<span
										class="border border-[#555] bg-[#e5e5e0] px-2 py-1 font-bold"
										aria-current="page">{page}</span
									>
								{:else}
									<a
										href={resolve(resultPageHref(page) as ArchiveHref)}
										class="border border-[#aaa] bg-white px-2 py-1 text-[#0645ad] hover:bg-[#f2f2ee] hover:underline"
										aria-label={`Page ${page}`}>{page}</a
									>
								{/if}
							{/each}
							{#if data.page * data.pageSize < data.selectedCount}
								<a
									href={resolve(resultPageHref(data.page + 1) as ArchiveHref)}
									class="text-[#0645ad] hover:underline">Next →</a
								>
							{/if}
						</nav>
					{/if}
				{:else}
					<div class="mt-4 border border-[#aaa] bg-white px-5 py-10 text-center">
						<p>No non-trivial identities have been recorded in this category.</p>
						<a
							href={resolve('/#contribute')}
							class="mt-2 inline-block text-sm text-[#0645ad] hover:underline"
							>Contribute the first one</a
						>
					</div>
				{/if}
			</section>
		{/if}

		{#if data.showRecent}
			<section
				class="mt-10 border-t-2 border-[#555] pt-6"
				aria-labelledby="search-coverage-heading"
			>
				<div class="flex flex-wrap items-end justify-between gap-3">
					<h2 id="search-coverage-heading" class="font-serif text-2xl font-bold">
						Search coverage
					</h2>
					<p class="text-sm text-[#555]">{data.searchClaims.length} search claims</p>
				</div>
				<p class="mt-1 text-sm leading-6 text-[#444]">
					Contributor-reported searches that found no additional identities up to the stated radius.
					These claims are not independently verified.
				</p>

				{#if data.searchClaims.length}
					<div class="mt-4 overflow-x-auto border border-[#aaa] bg-white">
						<table class="w-full min-w-[1480px] border-collapse text-sm" use:stickyHeader>
							<thead>
								<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
									<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Category</th>
									<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold"
										>Lower radius</th
									>
									<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold"
										>Upper radius</th
									>
									<th class="w-28 min-w-28 border-r border-[#bbb] px-3 py-2 font-bold">Type</th>
									<th class="w-40 min-w-40 border-r border-[#bbb] px-3 py-2 font-bold"
										>Researcher</th
									>
									<th class="w-64 min-w-64 border-r border-[#bbb] px-3 py-2 font-bold"
										>Tools used</th
									>
									<th class="w-32 min-w-32 border-r border-[#bbb] px-3 py-2 font-bold">Date</th>
									<th class="w-[28rem] min-w-[28rem] px-3 py-2 font-bold">Notes</th>
								</tr>
							</thead>
							<tbody>
								{#each data.searchClaims as claim (claim.id)}
									{@const claimCategory = categoryForId(claim.category_id)}
									<tr
										class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4] hover:bg-[#fffbdc]"
									>
										<td class="border-r border-[#ddd] px-3 py-3">
											<a
												href={data.categoryPaths[claim.category_id]}
												class="text-[#0645ad] hover:underline"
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

				<details class="mt-4 border border-[#aaa] bg-white">
					<summary class="cursor-pointer bg-[#e5e5e0] px-4 py-2.5 text-sm font-bold"
						>Report a completed search</summary
					>
					<form method="POST" action="?/claimSearch" class="border-t border-[#aaa] p-4 sm:p-5">
						<p class="mb-4 text-sm leading-6 text-[#444]">
							Use this to record the range a finished search covered, whether or not it found
							anything. Submit any new solutions with the form below first; this report states that
							the search found no others in the stated range. Please link to source code or a public
							tool where possible. Open methods make coverage claims easier to reproduce and extend.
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
															data.selectedCategory)}>{notation(category)}</option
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
							>Method and notes <span class="font-normal text-[#666]"
								>(optional, 500 characters)</span
							>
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
			</section>

			<details
				id="contribute"
				bind:open={contributeOpen}
				class="mt-6 scroll-mt-4 border border-[#aaa] bg-white"
			>
				<summary class="cursor-pointer bg-[#e5e5e0] px-4 py-2.5 text-sm font-bold">
					Contribute a result
				</summary>
				<form
					method="POST"
					action="?/submitIdentity#contribute"
					class="border-t border-[#aaa] p-4 sm:p-5"
				>
					<p class="mb-4 text-sm leading-6 text-[#444]">
						Enter one equation per line, up to 100 at a time. Powers may be omitted. The category is
						detected from the equation, and an identity that belongs to several categories is added
						to each of them; you can also choose one category. Invalid, disallowed non-primitive,
						and duplicate identities are skipped; every exact new identity is published.
						Non-primitive identities are allowed only for (<i>n</i>, <i>k</i>; <i>N</i>) with
						<i>N</i> ≠ 0.
					</p>
					<div class="grid gap-4 md:grid-cols-[220px_180px_1fr]">
						<label class="block text-sm font-bold">
							Category
							<select
								name="category"
								value={selectedForForm}
								onchange={chooseCategory}
								class="mt-1 block w-full border border-[#888] bg-white px-2 py-2 font-normal"
							>
								<option value={AUTO_CATEGORY}>Detect automatically</option>
								{#each exponentGroups as group (group.exponent)}
									<optgroup label={`${ordinal(group.exponent)} powers`}>
										{#each group.categories as category (category.id)}
											<option value={category.id}>{notation(category)}</option>
										{/each}
									</optgroup>
								{/each}
							</select>
						</label>

						<label class="block text-sm font-bold">
							Username
							<input
								name="username"
								bind:value={username}
								maxlength="32"
								required
								class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
							/>
						</label>

						<label class="block text-sm font-bold">
							Equations <span class="font-normal text-[#666]">(one per line)</span>
							<textarea
								name="equation"
								bind:value={equation}
								required
								maxlength="50099"
								rows="5"
								spellcheck="false"
								class="mt-1 block w-full border border-[#888] px-2 py-2 font-mono font-normal"
							></textarea>
							<span class="mt-1 block font-normal text-[#666]">
								{#if selectedForForm === AUTO_CATEGORY}
									Examples: <code>144^5 = 133^5 + 110^5 + 84^5 + 27^5</code>, or without powers
									<code>3 + 19 + 22 = 10 + 15 + 23</code>
								{:else if examples[selectedForForm]}
									Example: <code>{examples[selectedForForm]}</code>
								{:else}
									Format: <code
										>{structuralExample(
											data.categories.find((category) => category.id === selectedForForm)!
										)}</code
									>
								{/if}
							</span>
						</label>
					</div>

					<div class="mt-4 grid gap-4 sm:grid-cols-2">
						<label class="block text-sm font-bold"
							>Tool or program name
							<input
								name="resultToolName"
								bind:value={resultToolName}
								minlength="2"
								maxlength="80"
								required
								class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
							/>
						</label>
						<label class="block text-sm font-bold"
							>Tool or source-code link <span class="font-normal text-[#666]">(recommended)</span>
							<input
								name="resultToolUrl"
								bind:value={resultToolUrl}
								list="known-references"
								type="url"
								maxlength="300"
								placeholder="https://github.com/…"
								class="mt-1 block w-full border border-[#888] px-2 py-2 font-normal"
							/>
						</label>
					</div>

					<label class="absolute -left-[9999px]" aria-hidden="true"
						>Website<input name="website" tabindex="-1" autocomplete="off" /></label
					>

					{#if form?.kind === 'identity' && form.message}
						<p
							id="contribution-status"
							class={form.success
								? 'mt-4 border border-[#7ba17b] bg-[#eef8ee] px-3 py-2 text-sm text-[#235a23]'
								: 'mt-4 border border-[#c78f8f] bg-[#fff0f0] px-3 py-2 text-sm text-[#8a2020]'}
							role="status"
						>
							{form.message}
						</p>
					{/if}

					<div class="mt-4 flex flex-wrap items-center gap-4">
						<button
							type="submit"
							class="border border-[#333] bg-[#e7e7e2] px-4 py-2 text-sm font-bold shadow-[inset_0_1px_white] hover:bg-[#d8d8d2]"
							>Verify and publish</button
						>
						<span class="text-xs text-[#666]"
							>Exact integer check · duplicate detection · public record</span
						>
					</div>
				</form>
			</details>
		{/if}

		<datalist id="known-references">
			{#each data.references as reference (reference.id)}
				<option value={reference.url}>{reference.title}</option>
			{/each}
		</datalist>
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
