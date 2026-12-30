<script lang="ts">
	import { browser } from '$app/environment';
	import { resolve } from '$app/paths';
	import { EQUAL_TERMS_FAMILY, formatFamilies } from '$lib/elliptic-family';
	import { categoryCondition } from '$lib/category-conditions';
	import { normalizeIdentity, type IdentityShape } from '$lib/identity';
	import { TARGET_COUNT, TARGET_MAX, TARGET_MIN, targetPossible } from '$lib/target-range';
	import { onMount, tick } from 'svelte';
	import 'katex/dist/katex.min.css';
	import SiteHeader from '$lib/components/SiteHeader.svelte';
	import PowerStrip from '$lib/components/PowerStrip.svelte';
	import Parameterizations from '$lib/components/Parameterizations.svelte';
	import { formatDate } from '$lib/dates';
	import { hoverNotes } from '$lib/hover-notes';
	import { stickyHeader } from '$lib/sticky-header';
	import { fitColumns } from '$lib/fit-columns';
	import { AUTO_CATEGORY } from '$lib/auto-category';
	import { formatAlso, parseAlso, signedNote } from '$lib/multigrade';
	import { paginationPages } from '$lib/pagination';
	import { MATRIX_SIDE, matrixCell, shortCount, tint } from '$lib/category-matrix';
	import { parseStoredTerms } from '$lib/terms';
	import { categoryEquationHtml, categoryEquationTex, categoryLabelTex } from '$lib/category-tex';

	type ArchiveHref =
		`/${string}/${string}/` | `/${string}/${string}/?${string}` | `/${string}/${string}/#${string}`;

	let { data, form } = $props();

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
	let equation = $state(initialEquation());
	let username = $state(initialUsername());
	// The N coverage table is built when it is opened.
	let coverageOpen = $state(false);
	let resultToolName = $state('');
	let resultToolUrl = $state('');
	let contributionStorageReady = $state(false);
	let contributeOpen = $state(initiallyOpenContribution());
	// The category under the pointer in the selector, described beside it.
	let hoveredCategory = $state<(typeof data.categories)[number] | null>(null);
	// KaTeX, loaded after the page is shown (see readoutTex).
	let renderTex = $state<((tex: string) => string) | null>(null);
	let selectedCategory = $derived(
		data.categories.find((category) => category.id === data.selectedCategory)
	);
	let hasEqualTermsFamily = $derived(
		data.families.some((family) => family.k === EQUAL_TERMS_FAMILY)
	);
	let kFamilyCount = $derived(
		data.families.filter((family) => family.k !== EQUAL_TERMS_FAMILY).length
	);
	// Whether the grid also has the cells without a category, where only
	// parameterizations are known. Off for a first visit: the grid is then the
	// categories of the archive and nothing else. The choice is kept in the
	// browser; a visitor who is looking at such a cell sees them regardless.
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
	// The categories of the power being read (the server sends only those) and
	// their selector.
	let selectedExponentGroup = $derived(
		selectedCategory
			? { categories: data.categories, matrix: categoryMatrix(data.categories) }
			: undefined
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
	// only on a page where some row describes its tool in words; references are
	// shown as numbers such as [116] and need none.
	function toolsWidth(rows: Array<{ tool_name: string | null; tool_reference_ids: number[] }>) {
		return rows.some(
			(row) => row.tool_reference_ids.length === 0 && (row.tool_name?.length ?? 0) > 16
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
			(data.showRecent ||
			data.viewedShape ||
			data.page !== 1 ||
			data.familyFilter ||
			data.reversed ||
			data.sort === 'date'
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
			gridFamilies = localStorage.getItem(GRID_FAMILIES) === '1';
		} catch {
			// Storage may be refused: the grid then shows the categories only.
		}
		import('katex').then(({ default: katex }) => {
			renderTex = (tex) => katex.renderToString(tex, { throwOnError: false });
		});
		try {
			const stored = localStorage.getItem(contributionDraftKey);
			if (stored) {
				const draft = JSON.parse(stored) as Partial<{
					username: string;
					equation: string;
					resultToolName: string;
					resultToolUrl: string;
				}>;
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

	// A table opened by a click shows its first rows at once and the others a
	// moment later. A hundred identities of thirty terms each took a phone two
	// or three seconds to place, and nothing appeared until all were there; the
	// part on screen is a fraction of that. The page as the server sends it,
	// and one opened at a row further down (#n-123), has every row from the start.
	const FIRST_ROWS = 15;
	let rowsShown = $state(Infinity);
	// Rows that are already on the page are kept as they are, which costs
	// nothing: a table that keeps most of its rows (a column shown or hidden)
	// is not cut short.
	let onPage: Set<string> | null = null;
	$effect.pre(() => {
		const ids = data.submissions.map((submission) => submission.id);
		const before = onPage;
		onPage = new Set(ids);
		if (before === null) return;
		const kept = ids.filter((id) => before.has(id)).length;
		if (ids.length <= FIRST_ROWS || kept * 2 > ids.length || location.hash) {
			rowsShown = Infinity;
			return;
		}
		rowsShown = FIRST_ROWS;
		// After the first rows are on screen.
		let timer = 0;
		const frame = requestAnimationFrame(() => {
			timer = window.setTimeout(() => (rowsShown = Infinity), 0);
		});
		return () => {
			cancelAnimationFrame(frame);
			clearTimeout(timer);
		};
	});
	const shownSubmissions = $derived(
		rowsShown < data.submissions.length ? data.submissions.slice(0, rowsShown) : data.submissions
	);

	$effect(() => {
		if (!browser || !contributionStorageReady) return;
		try {
			localStorage.setItem(
				contributionDraftKey,
				JSON.stringify({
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
		document.getElementById('contribute')?.scrollIntoView({ block: 'start' });
	}

	function notation(category: (typeof data.categories)[number]) {
		return (
			category.notation ?? `(${category.exponent}, ${category.left_count}, ${category.right_count})`
		);
	}

	type Category = (typeof data.categories)[number];

	// The selector of a power: every equal-sum category (k, a, b) as a cell at row
	// a, column b, and the rest (integer targets) as chips. A near-miss category
	// is left out when its solutions are all equal sums of other categories (see
	// coveredNearMiss), unless it is the page being read.
	function categoryMatrix(categories: Category[]) {
		const key = (category: Category) => `${category.left_count},${category.right_count}`;
		// One equal-sum category per cell: the first listed, should two share a shape.
		const placed = categories.filter(
			(category, index) =>
				category.format === 'equality' &&
				categories.findIndex(
					(other) => other.format === 'equality' && key(other) === key(category)
				) === index
		);
		const chips = categories.filter(
			(category) =>
				!placed.includes(category) &&
				(category.format !== 'near_miss' ||
					category.id === data.selectedCategory ||
					!coveredNearMiss(category, placed))
		);
		const cells = new Map(placed.map((category) => [key(category), category]));
		// Numbers of terms that have a parameterization giving solutions of this
		// power and no category: a cell that only shows the families, since nothing can be sent
		// in for it. Shapes far to the right of the grid are left out, so that a
		// family with forty terms does not stretch it; the list of all families
		// has those.
		const power = categories[0]?.exponent ?? 0;
		const reach = Math.max(2 * power, ...placed.map((category) => category.right_count));
		const available = new Map(
			Object.entries(data.familyShapes ?? {})
				.filter(([shape]) => !cells.has(shape))
				.map(([shape, grade]) => {
					const [a, b] = shape.split(',').map(Number);
					return [shape, { a, b, grade }] as const;
				})
				.filter(([, shape]) => shape.b <= reach)
		);
		// Drawn when the visitor asked for them, or is looking at one.
		const families = gridFamilies || data.viewedShape ? available : new Map<string, never>();
		const extra = [...families.values()];
		const rows = Array.from(
			new Set([...placed.map((category) => category.left_count), ...extra.map(({ a }) => a)])
		).sort((left, right) => left - right);
		const widths = [...placed.map((category) => category.right_count), ...extra.map(({ b }) => b)];
		const from = Math.min(...widths);
		const columns = widths.length
			? Array.from({ length: Math.max(...widths) - from + 1 }, (_, index) => from + index)
			: [];
		return { cells, families, rows, columns, chips, available: available.size };
	}

	// A near miss (k, a, b; ±1) is an equal sum with a term 1 on one side or the
	// other, so it needs no chip of its own once both of those categories exist.
	function coveredNearMiss(category: Category, equalSums: Category[]) {
		const has = (one: number, other: number) =>
			equalSums.some(
				(equal) =>
					equal.left_count === Math.min(one, other) && equal.right_count === Math.max(one, other)
			);
		return (
			has(category.left_count + 1, category.right_count) &&
			has(category.left_count, category.right_count + 1)
		);
	}

	// The typeset name and equation of the category in the readout. The server
	// supplies them for the page being read; for a cell under the pointer KaTeX
	// renders them here once it has loaded, and until then plain markup is shown.
	function readoutTex(category: Category) {
		if (category.id === data.selectedCategory && data.selectedTex) return data.selectedTex;
		if (!renderTex) return null;
		return {
			label: renderTex(categoryLabelTex(category)),
			equation: renderTex(categoryEquationTex(category))
		};
	}

	function shortNotation(category: Category) {
		const condition = categoryCondition(category.id);
		return category.format === 'target'
			? `${category.left_count} terms = N`
			: `${category.left_count} vs ${category.right_count}${condition ? `, ${condition.short}` : ''}${category.format === 'near_miss' ? ', ±1' : ''}`;
	}

	function isNegative(value: string | number) {
		return String(value).startsWith('-');
	}

	function absoluteTerm(value: string | number) {
		return isNegative(value) ? String(value).slice(1) : String(value);
	}

	// An identity as a run of terms, as HTML. Each term, with the sign or the
	// equals sign before it, stays in one piece, and the run may break between
	// terms: a long identity then takes several lines in its column instead of
	// pushing the other columns out of sight (see .identity in layout.css).
	// It is written as one string per row: a page of a hundred identities of
	// thirty terms is then a hundred pieces for the browser to place, where a
	// template would have it build and track some twelve thousand elements one
	// by one, which a phone took a second over. Terms are integers; anything
	// else in one is dropped.
	const digits = (value: string | number) => String(value).replace(/[^0-9]/g, '');
	function identityHtml(
		identity: ReturnType<typeof normalizeIdentity>,
		exponent: number,
		format: 'equality' | 'near_miss' | 'target' | undefined
	) {
		const power = `<sup>${Number(exponent)}</sup>`;
		let html = '';
		identity.left.forEach((term, index) => {
			const sign = index
				? `<span class="px-1">${isNegative(term) ? '−' : '+'}</span>`
				: isNegative(term)
					? '−'
					: '';
			html += `<span class="term">${sign}${digits(term)}${power}</span><wbr>`;
		});
		identity.right.forEach((term, index) => {
			const sign = index ? '<span class="px-1">+</span>' : '<span class="sol-eq">=</span>';
			html += `<span class="term">${sign}${String(term).replace(/[^0-9-]/g, '')}${format === 'target' ? '' : power}</span><wbr>`;
		});
		if (format === 'near_miss') {
			html += `<span class="term"><span class="px-1">${Number(identity.residual) < 0 ? '−' : '+'}</span>1</span>`;
		}
		return html;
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
		reversed = data.reversed,
		family = data.familyFilter,
		also = currentAlso()
	}: {
		page?: number;
		sort?: 'date' | null;
		reversed?: boolean;
		family?: string | null;
		also?: string | null;
	} = {}) {
		const parameters = [
			family ? `k=${encodeURIComponent(family)}` : '',
			also ? `also=${also}` : '',
			sort ? `sort=${sort}` : '',
			reversed ? 'order=reverse' : '',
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
	function signedNoteOf(leftTerms: string, rightTerms: string, exponent: number) {
		return signedNote(parseStoredTerms(leftTerms), parseStoredTerms(rightTerms), exponent);
	}

	function resultPageHref(page: number) {
		return categoryHref({ page });
	}

	function referenceNumber(id: number) {
		return referenceNumbers.get(id) ?? id;
	}

	function referenceTitle(id: number) {
		return referenceTitles.get(id) ?? 'Reference';
	}
</script>

<!-- What is known around the category being read: its search coverage, the
     research notes and open problems tagged with it, and why it is restricted.
     Shown beside the selector. -->
{#snippet categoryInfo()}
	{#if data.coverage}
		{@const best = data.coverage.best}
		<p class="text-sm leading-6 text-[#333]">
			<span class="font-bold">Search coverage:</span>
			{#if best}
				searched exhaustively to {BigInt(best.upper).toLocaleString('en-US')} by {best.username}
			{:else}
				no exhaustive search from 0 reported
			{/if}
			·
			<a
				href={resolve(`/research/search-coverage/#category-${data.selectedCategory}`)}
				class="text-[#0645ad] hover:underline"
				>{data.coverage.count}
				{data.coverage.count === 1 ? 'claim' : 'claims'}</a
			>
			·
			<a
				href={resolve(`/research/search-coverage/?category=${data.selectedCategory}#report`)}
				class="text-[#0645ad] hover:underline">Report a search</a
			>
		</p>
	{:else if !data.showRecent}
		<p class="text-sm leading-6 text-[#333]">
			<span class="font-bold">Search coverage:</span> none reported ·
			<a
				href={resolve(`/research/search-coverage/?category=${data.selectedCategory}#report`)}
				class="text-[#0645ad] hover:underline">Report a search</a
			>
		</p>
	{/if}
	{#if data.researchPosts.length}
		{@const notes = data.researchPosts.filter((post) => post.kind === 'note')}
		{@const problems = data.researchPosts.filter((post) => post.kind === 'problem')}
		<!-- Folded, since a category can have a dozen of each; one line when closed. -->
		<div class="flex flex-wrap items-start gap-x-6 gap-y-1 text-sm leading-6 text-[#333]">
			{#each [{ label: 'research note', posts: notes }, { label: 'open problem', posts: problems }] as group (group.label)}
				{#if group.posts.length}
					<details class="min-w-0">
						<summary class="cursor-pointer font-bold text-[#0645ad] hover:underline">
							{group.posts.length}
							{group.label}{group.posts.length === 1 ? '' : 's'}
						</summary>
						<ul class="mt-1 mb-1 list-disc space-y-0.5 pl-5">
							{#each group.posts as post (post.slug)}
								<li>
									<a
										data-sveltekit-reload
										href={resolve(`/research/${post.slug}/`)}
										class="text-[#0645ad] hover:underline">{@html post.titleHtml}</a
									>
								</li>
							{/each}
						</ul>
					</details>
				{/if}
			{/each}
		</div>
	{/if}
	{#if categoryCondition(data.selectedCategory)?.about}
		<p class="text-sm leading-6 text-[#333]">
			{categoryCondition(data.selectedCategory)?.about}
		</p>
	{/if}
{/snippet}

<!-- The tools column of a result row: every reference as its number, tools
     first and sources after them. The title is a hover note on the number,
     which leads to the entry on the references page. A tool that is only
     described in words is shown in words. -->
{#snippet rowReferences(row: {
	tool_name: string | null;
	tool_reference_ids: number[];
	source_reference_ids: number[];
})}
	{#each row.tool_reference_ids as id, index (id)}
		<a
			href={resolve(`/references/#reference-${id}`)}
			data-note={referenceTitle(id)}
			class={['hover-note cursor-pointer text-[#0645ad]', index ? 'ml-1' : '']}
			>[{referenceNumber(id)}]</a
		>
	{/each}
	{#if row.tool_reference_ids.length === 0 && row.tool_name}{row.tool_name}{/if}
	{#each row.source_reference_ids as id (id)}
		<a
			href={resolve(`/references/#reference-${id}`)}
			data-note={`Source: ${referenceTitle(id)}`}
			class="hover-note ml-1 cursor-pointer text-[#555]">[{referenceNumber(id)}]</a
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
		{#snippet contribute()}
			<a
				href={data.showRecent ? '#contribute' : resolve('/#contribute')}
				onclick={openContributionForm}
				class="site-button">Contribute</a
			>
		{/snippet}

		<PowerStrip
			powers={data.powers}
			current={data.showRecent ? 'recent' : (selectedCategory?.exponent ?? null)}
		/>
		{#if !data.showRecent && selectedExponentGroup}
			{@const matrix = selectedExponentGroup.matrix}
			{@const shown = hoveredCategory ?? (data.viewedShape ? null : selectedCategory)}
			<nav class="border-t border-[#ddd] bg-white" aria-label="Subproblems">
				<div class="mx-auto max-w-6xl px-4 py-2 text-sm sm:px-6">
					{#if matrix.chips.length}
						<div class="mb-2 flex flex-wrap items-baseline gap-x-2 gap-y-1.5">
							{#each matrix.chips as category (category.id)}
								{@const count = Number(category.submission_count)}
								{@const current = category.id === data.selectedCategory && !data.viewedShape}
								<a
									href={data.categoryPaths[category.id]}
									aria-current={current ? 'page' : undefined}
									onmouseenter={() => (hoveredCategory = category)}
									onmouseleave={() => (hoveredCategory = null)}
									class={[
										'inline-flex items-baseline gap-1.5 border px-2 py-0.5',
										current
											? 'border-[#555] bg-[#e5e5e0] font-bold text-[#202020]'
											: count
												? 'border-[#aaa] bg-white text-[#0645ad] hover:bg-[#f2f2ee] hover:underline'
												: 'border-[#b8860b] bg-[#fdf8ea] text-[#0645ad] hover:bg-[#f8efd3] hover:underline'
									]}
								>
									{shortNotation(category)}
									<span class="text-xs font-normal text-[#666]"
										>{count.toLocaleString('en-US')}</span
									>
								</a>
							{/each}
						</div>
					{/if}
					<div class="flex flex-wrap items-start gap-x-6 gap-y-2">
						{#if matrix.rows.length}
							<!-- The grid takes the width it needs at full cell size, or all the
							     room there is; the cells then size themselves (layout.css). -->
							<div
								class="max-w-full overflow-x-auto"
								style={`width: min(100%, ${matrix.columns.length * matrixCell(matrix.columns.length) + MATRIX_SIDE}px)`}
							>
								<div
									class="category-matrix-fit"
									style={`--columns: ${matrix.columns.length}; --matrix-cell: ${matrixCell(matrix.columns.length)}px; min-width: ${matrix.columns.length * 11 + MATRIX_SIDE}px`}
								>
									<table class="category-matrix" onmouseleave={() => (hoveredCategory = null)}>
										<thead>
											<tr>
												<th class="corner" title="a terms on one side, b terms on the other"
													>a \ b</th
												>
												{#each matrix.columns as b (b)}<th class={b % 2 ? 'odd' : undefined}>{b}</th
													>{/each}
											</tr>
										</thead>
										<tbody>
											{#each matrix.rows as a (a)}
												<tr>
													<th class="side">{a}</th>
													{#each matrix.columns as b (b)}
														{@const category = matrix.cells.get(`${a},${b}`)}
														{#if category}
															{@const count = Number(category.submission_count)}
															{@const current =
																category.id === data.selectedCategory && !data.viewedShape}
															{@const grade =
																data.gridGrades[
																	`${Math.min(category.left_count, category.right_count)},${Math.max(category.left_count, category.right_count)}`
																]}
															<td class="has">
																<a
																	href={data.categoryPaths[category.id]}
																	aria-current={current ? 'page' : undefined}
																	aria-label={`${notation(category)}: ${count ? `${count.toLocaleString('en-US')} verified` : 'no solution yet'}${category.note ? ', does not hold every known solution' : ''}${grade ? `, infinitely many known (${grade.startsWith('family') ? 'parametric family' : 'elliptic curve'}${grade.endsWith('derived') ? ', derived from another category' : ''})` : ''}`}
																	class={[
																		count ? tint(count) : 'open',
																		current && 'current',
																		category.note && 'starred',
																		grade
																	]}
																	data-length={count ? shortCount(count).length : undefined}
																	onmouseenter={() => (hoveredCategory = category)}
																	onfocus={() => (hoveredCategory = category)}
																	onblur={() => (hoveredCategory = null)}
																	>{count ? shortCount(count) : ''}</a
																>
															</td>
														{:else if matrix.families.has(`${a},${b}`)}
															{@const grade = matrix.families.get(`${a},${b}`)?.grade}
															{@const power = data.categories[0]?.exponent}
															{@const viewing =
																data.viewedShape?.left === a && data.viewedShape?.right === b}
															<!-- Solutions of this power with these numbers of terms that
															     are on the Multigrade page, since they hold for lower
															     powers too. -->
															{@const stored = data.multigradeCounts?.[`${a},${b}`] ?? 0}
															<td class="has families-only">
																<!-- eslint-disable svelte/no-navigation-without-resolve -- built on resolve() -->
																<a
																	href={`${data.categoryPaths[data.selectedCategory]}?shape=${a},${b}`}
																	data-sveltekit-noscroll
																	aria-current={viewing ? 'true' : undefined}
																	class={[grade, viewing && 'current']}
																	title={`(${power}, ${a}, ${b}): no category, but infinitely many solutions are known (${grade === 'family' ? 'parametric family' : 'elliptic curve'})${stored ? `; ${stored} that also hold for lower powers are on the Multigrade page` : ''}. Click to show the parameterizations.`}
																	aria-label={`(${power}, ${a}, ${b}): no category; parameterizations known (${grade === 'family' ? 'parametric family' : 'elliptic curve'})${stored ? `; ${stored} solutions on the Multigrade page` : ''}`}
																	onmouseenter={() => (hoveredCategory = null)}
																	data-length={stored ? shortCount(stored).length : undefined}
																	>{stored ? shortCount(stored) : ''}</a
																>
															</td>
															<!-- eslint-enable svelte/no-navigation-without-resolve -->
														{:else}
															<td></td>
														{/if}
													{/each}
												</tr>
											{/each}
										</tbody>
									</table>
								</div>
							</div>
						{/if}
						<div class="min-w-0 flex-1 basis-64 space-y-1.5">
							{#if shown}
								{@const count = Number(shown.submission_count)}
								{@const tex = readoutTex(shown)}
								<p class="leading-7" aria-live="off">
									{#if tex}
										<span class="text-base">{@html tex.label}</span>
									{:else}
										<span class="font-serif text-base font-bold">{notation(shown)}</span>
									{/if}
									{#if shown.note}<span
											class="text-[#8a6d1f]"
											title="Does not hold every known solution">★</span
										>{/if}
									<span class="ml-2 text-base whitespace-nowrap">
										{#if tex}{@html tex.equation}{:else}<span class="font-serif"
												>{@html categoryEquationHtml(shown)}</span
											>{/if}
									</span>
								</p>
								<p class="text-[13px] text-[#555]">
									{count
										? `${count.toLocaleString('en-US')} verified ${count === 1 ? 'solution' : 'solutions'}`
										: 'No solution yet'}{#if shown.note}. {shown.note}{/if}
								</p>
							{/if}
							{#if data.viewedShape && !hoveredCategory}
								<!-- A shape without a category: what is said of the category it
								     was reached from (search coverage, notes, problems) is not
								     about it, so the panel names the shape and nothing else. -->
								<p class="leading-7">
									<span class="text-base">{@html data.viewedShape.label}</span>
									<span class="ml-2 text-base whitespace-nowrap"
										>{@html data.viewedShape.equation}</span
									>
								</p>
								<p class="text-[13px] text-[#555]">
									No category in the archive: no solutions are accepted here, and no search is
									recorded for it.
								</p>
							{:else if !data.viewedShape}
								<div class="space-y-1 border-t border-[#e2e2dd] pt-1.5">
									{@render categoryInfo()}
								</div>
							{/if}
						</div>
					</div>
					{#if matrix.available}
						<!-- On a line of its own under the grid: beside a grid of two columns
						     there is no room for it, and a power without categories of equal
						     sums has no grid until this is switched on. -->
						<label class="mt-2 flex w-fit items-baseline gap-1.5 text-xs text-[#555]">
							<input
								type="checkbox"
								checked={gridFamilies || Boolean(data.viewedShape)}
								disabled={Boolean(data.viewedShape)}
								onchange={(event) => setGridFamilies(event.currentTarget.checked)}
							/>
							<span
								>Show parameterizations without a category
								<span class="text-[#777]">({matrix.available})</span></span
							>
						</label>
					{/if}
				</div>
			</nav>
		{/if}
	</SiteHeader>

	<main class="mx-auto max-w-6xl px-4 py-4 sm:px-6 sm:py-9" use:hoverNotes>
		{#if data.showRecent}
			<section
				class="mb-4 border border-[#aaa] bg-white p-4 sm:mb-6 sm:p-6"
				aria-labelledby="welcome-heading"
			>
				<h2 id="welcome-heading" class="font-serif text-xl font-bold sm:text-2xl">
					Welcome to the archive of equal sums of like powers
				</h2>
				<div class="mt-3 grid gap-x-8 gap-y-5 md:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
					<div class="min-w-0 space-y-3 text-sm leading-6 text-[#333]">
						<p>This site collects known solutions of equal sums of like powers.</p>
						<dl class="grid grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-2">
							<dt>{@html data.notationFormulas.equalLabel}</dt>
							<dd>
								<span class="block overflow-x-auto overflow-y-hidden"
									>{@html data.notationFormulas.equalEquation}</span
								>
								Equal sums of positive <i>k</i>-th powers, with
								{@html data.notationFormulas.aLeB}.
							</dd>
							<dt>{@html data.notationFormulas.targetLabel}</dt>
							<dd>
								<span class="block overflow-x-auto overflow-y-hidden"
									>{@html data.notationFormulas.targetEquation}</span
								>
								Powers of positive or negative integers that add up to a target, for
								{@html data.notationFormulas.targetRange}.
							</dd>
						</dl>
						<p>
							Choose a power in the bar above to browse its categories. New solutions can be added
							by anyone with the form at the bottom of this page. The Research pages hold notes on
							the known results, the methods behind them and the open problems.
						</p>
						<p class="flex flex-wrap gap-x-4 gap-y-1">
							<a href={resolve('/references/')} class="text-[#0645ad] hover:underline">References</a
							>
							<a
								href="#contribute"
								onclick={openContributionForm}
								class="text-[#0645ad] hover:underline">Contribute a result</a
							>
							<a href={resolve('/research/search-coverage/')} class="text-[#0645ad] hover:underline"
								>Search coverage</a
							>
							<a
								href={resolve('/download')}
								rel="nofollow"
								download
								data-sveltekit-reload
								class="text-[#0645ad] hover:underline">Download all solutions (CSV)</a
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
						</ul>
					</div>
				</div>
			</section>

			<section
				class="mb-6 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:mb-9 sm:p-6"
				aria-labelledby="news-heading"
			>
				<p class="text-xs font-bold tracking-wider text-[#7a5d12] uppercase">
					News · 4 December 2026
				</p>
				<h2 id="news-heading" class="mt-1 font-serif text-xl font-bold sm:text-2xl">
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
					<h1 id="recent-heading" class="font-serif text-2xl font-bold sm:text-3xl">
						Recent Results
					</h1>
				</div>
				<div class="relative mt-4 overflow-x-auto border border-[#aaa] bg-white">
					<table class="w-full border-collapse text-sm" use:fitColumns use:stickyHeader>
						<thead>
							<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap"
									>Category</th
								>
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold">Identity</th>
								<th class="min-w-40 border-r border-[#bbb] px-2 py-1.5 font-bold">Contributor</th>
								<th class="border-r border-[#bbb] px-2 py-1.5 font-bold whitespace-nowrap">Date</th>
								<th class={['px-2 py-1.5 font-bold', toolsWidth(data.recentResults)]}
									>Tools / sources</th
								>
							</tr>
						</thead>
						<tbody>
							{#each data.recentResults as result (result.id)}
								{@const identity = normalizeIdentity(result.left_terms, result.right_terms, result)}
								<tr class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4]">
									<td class="border-r border-[#ddd] px-2 py-2 whitespace-nowrap">
										<a
											href={result.multigrade?.href ?? data.categoryPaths[result.category_id]}
											class="text-[#0645ad] hover:underline"
										>
											{result.multigrade?.label ??
												result.notation ??
												`(${result.exponent}, ${result.left_count}, ${result.right_count})`}
										</a>
									</td>
									<td
										class="identity border-r border-[#ddd] py-2 pr-2 font-serif text-base"
										title={plainIdentity(result.left_terms, result.right_terms, result)}
									>
										<div class="identity-line">
											{@html identityHtml(identity, result.exponent, result.format)}
										</div>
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
		{:else if data.viewedShape}
			<!-- Solutions of this equation kept on the Multigrade page. -->
			{@const stored =
				data.multigradeCounts?.[`${data.viewedShape.left},${data.viewedShape.right}`] ?? 0}
			<section aria-labelledby="shape-heading">
				<h1 id="shape-heading" class="overflow-x-auto text-xl leading-8 whitespace-nowrap">
					{@html data.viewedShape.label}
					<span class="ml-2">{@html data.viewedShape.equation}</span>
				</h1>
				<p
					class="mt-2 mb-4 max-w-3xl border border-[#b8860b] bg-[#fdf8ea] px-3 py-2 text-sm leading-6"
				>
					The archive has no category for these numbers of terms and accepts no submissions for this
					equation. Infinitely many solutions are known, from the parameterizations below.
					{#if stored}
						<!-- eslint-disable svelte/no-navigation-without-resolve -- built on resolve() -->
						<a
							href={`${resolve('/multigrade/')}?k=${data.categories[0]?.exponent}&shape=${data.viewedShape.left},${data.viewedShape.right}`}
							class="text-[#0645ad] hover:underline"
							>{stored.toLocaleString('en')}
							{stored === 1 ? 'solution is' : 'solutions are'} listed on the Multigrade page</a
						>, where they are kept because they hold for lower powers as well.
						<!-- eslint-enable svelte/no-navigation-without-resolve -->
					{/if}
					<a
						href={data.categoryPaths[data.selectedCategory]}
						data-sveltekit-noscroll
						class="text-[#0645ad] hover:underline">Back to the category</a
					>
				</p>
				<Parameterizations
					families={data.viewedShape.families}
					power={data.categories[0]?.exponent}
					subject="this equation"
					prominent
					expanded
				/>
			</section>
		{:else}
			<section aria-labelledby="leaderboard-heading">
				<!-- The selector above names the category, so the heading is kept for
				     search engines and screen readers only. -->
				<h1 id="leaderboard-heading" class="sr-only">{data.heading}</h1>
				{#if !selectedExponentGroup}
					<div class="mb-3 space-y-1.5">
						{@render categoryInfo()}
						{#if selectedCategory?.note && !data.families.length}
							<p
								class="max-w-3xl border-l-[3px] border-[#8a6d1f] bg-[#fffaeb] px-3 py-1.5 text-sm leading-6 text-[#5c4710]"
							>
								<span class="font-bold">★ What this category accepts.</span>
								{selectedCategory.note}
							</p>
						{/if}
					</div>
				{/if}
				{#if selectedCategory?.format === 'target'}
					<div class="mb-4 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:p-5">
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
						<!-- The cells are built when the table is opened: thousands of cells
						     that few visitors look at were a third of the page. -->
						<details class="mt-3" bind:open={coverageOpen}>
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
								{#if coverageOpen}
									{#each possibleTargets as n (n)}
										<div
											data-covered={targetCoverage.has(n) ? '' : undefined}
											title={targetCoverage.has(n)
												? `N=${n}: ${targetCoverage.get(n)} solution(s)`
												: `N=${n}: not found`}
											class={targetCoverage.has(n) ? 'cov-has' : 'cov-none'}
										>
											{n}
										</div>
									{/each}
								{/if}
							</div>
						</details>
					</div>
				{/if}

				{#if data.families.length}
					<div class="mb-4 border-2 border-[#8a6d1f] bg-[#fffaeb] p-4 sm:p-5">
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

				<Parameterizations
					families={data.parameterizations}
					derived={data.derivedFamily}
					power={selectedCategory?.exponent}
					subject="this category"
					prominent
				/>

				<nav
					class="flex flex-wrap items-center gap-y-2 border-b-2 border-[#555] pb-3 text-sm"
					aria-label="Result sorting"
				>
					<span class="font-bold">Sort by:</span>
					<a
						href={resolve(categoryHref({ sort: null, reversed: false }) as ArchiveHref)}
						class={data.sort !== 'date'
							? 'ml-2 font-bold text-[#202020]'
							: 'ml-2 text-[#0645ad] hover:underline'}
						>{selectedCategory?.format === 'target' ? 'N' : 'Highest term'}</a
					>
					<span class="px-1 text-[#888]">|</span>
					<a
						href={resolve(categoryHref({ sort: 'date', reversed: false }) as ArchiveHref)}
						rel="nofollow"
						class={data.sort === 'date'
							? 'font-bold text-[#202020]'
							: 'text-[#0645ad] hover:underline'}>Date</a
					>
					<a
						href={resolve(
							`/export.csv?category=${data.selectedCategory}&sort=${data.sort}${data.familyFilter ? `&k=${encodeURIComponent(data.familyFilter)}` : ''}${data.alsoFilter.length ? `&also=${data.alsoFilter.join(',')}` : ''}`
						)}
						rel="nofollow"
						download
						data-sveltekit-reload
						class="ml-auto border border-[#888] bg-white px-2 py-1 text-[#0645ad] hover:bg-[#f0f0ec] hover:underline"
						>Export CSV</a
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

				{#if data.submissions.length}
					<div class="relative mt-4 overflow-x-auto border border-[#aaa] bg-white">
						<table class="w-full border-collapse text-sm" use:fitColumns use:stickyHeader>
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
									<th class={['px-2 py-1.5 font-bold', toolsWidth(data.submissions)]}
										>Tools / sources</th
									>
								</tr>
							</thead>
							<tbody>
								{#each shownSubmissions as submission (submission.id)}
									{@const identity = normalizeIdentity(
										submission.left_terms,
										submission.right_terms,
										selectedCategory!
									)}
									<tr id={targetAnchors.get(submission.id)} class="sol-row scroll-mt-4">
										<td
											class="identity sol-identity"
											title={plainIdentity(
												submission.left_terms,
												submission.right_terms,
												selectedCategory!
											)}
										>
											<div class="identity-line">
												{@html identityHtml(
													identity,
													selectedCategory!.exponent,
													selectedCategory!.format
												)}
											</div>
											<span class="sr-only select-none"
												>({searchableIdentity(
													submission.left_terms,
													submission.right_terms,
													selectedCategory!
												)})</span
											>
										</td>
										{#if data.families.length}
											<td class="sol-cell whitespace-nowrap"
												>{submission.family_k ? formatFamilies(submission.family_k) : ''}</td
											>
										{/if}
										{#if data.alsoShown}
											<td class="sol-cell">
												{#each parseAlso(submission.also_exponents) as also, index (also.exponent)}
													{index ? ', ' : ''}{#if also.signed}<span
															class="hover-note whitespace-nowrap"
															role="button"
															tabindex="0"
															data-note={browser
																? signedNoteOf(
																		submission.left_terms,
																		submission.right_terms,
																		also.exponent
																	)
																: undefined}>{formatAlso(also)}</span
														>{:else}<span class="whitespace-nowrap">{formatAlso(also)}</span>{/if}
												{/each}
											</td>
										{/if}
										<td class="sol-cell">{submission.username}</td>
										<td class="sol-cell whitespace-nowrap"
											>{#if submission.date_note}<span
													class="hover-note"
													role="button"
													tabindex="0"
													data-note={submission.date_note}>{formatDate(submission.created_at)}</span
												>{:else}{formatDate(submission.created_at)}{/if}</td
										>
										<td class="sol-tools">
											{@render rowReferences(submission)}
										</td>
									</tr>
								{/each}
							</tbody>
						</table>
					</div>
					<p class="mt-2 text-xs text-[#666]">
						Sorted by {data.sort === 'n'
							? `N, ${data.reversed ? 'largest' : 'smallest'} first`
							: data.sort === 'highest'
								? `highest term, ${data.reversed ? 'largest' : 'smallest'} first`
								: `discovery date, ${data.reversed ? 'oldest' : 'newest'} first`}.
						<a
							href={resolve(categoryHref({ reversed: !data.reversed }) as ArchiveHref)}
							rel="nofollow"
							class="text-[#0645ad] hover:underline">Reverse the order</a
						>. Scroll horizontally on narrow screens.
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
			<details
				id="contribute"
				bind:open={contributeOpen}
				class="mt-10 scroll-mt-4 border border-[#aaa] bg-white"
			>
				<summary class="cursor-pointer bg-[#e5e5e0] px-4 py-2.5 text-sm font-bold">
					Contribute a result
				</summary>
				<form
					method="POST"
					action="?/submitIdentity#contribute"
					class="border-t border-[#aaa] p-4 sm:p-5"
				>
					<div class="mb-4 max-w-3xl text-sm leading-6 text-[#444]">
						<p>
							Enter one equation per line, up to 100 at a time; powers may be omitted. Each line is
							checked with exact integer arithmetic and is added when all of this holds:
						</p>
						<ul class="mt-1 list-disc space-y-0.5 pl-5">
							<li>
								The two sides are equal, and the equation has the shape of a category on the site.
							</li>
							<li>
								For an equal sum (<i>k</i>, <i>a</i>, <i>b</i>): every term is a positive integer,
								so no zero and no negative term; no term occurs on both sides; and the terms have no
								common factor.
							</li>
							<li>
								For a target (<i>k</i>, <i>m</i>; <i>N</i>): terms may be negative or zero, but
								<i>x</i> and −<i>x</i> may not both occur; <i>N</i> lies between {TARGET_MIN} and
								{TARGET_MAX.toLocaleString('en-US')}; a common factor is allowed unless <i>N</i> = 0.
							</li>
							<li>
								For three cubes with <i>N</i> a cube or twice a cube: no term has more than 7 digits,
								because formulas give infinitely many larger solutions.
							</li>
							<li>
								No term has more than 100 digits, and the identity is not on the site already.
							</li>
						</ul>
					</div>
					<input type="hidden" name="category" value={AUTO_CATEGORY} />
					<label class="block text-sm font-bold">
						Equations <span class="font-normal text-[#666]">(one per line)</span>
						<textarea
							name="equation"
							bind:value={equation}
							required
							maxlength="50099"
							rows="6"
							spellcheck="false"
							class="mt-1 block w-full border border-[#888] px-2 py-2 font-mono font-normal"
						></textarea>
						<span class="mt-1 block text-xs font-normal text-[#666]">
							With powers, <code>144^5 = 133^5 + 110^5 + 84^5 + 27^5</code>, or without,
							<code>3 + 19 + 22 = 10 + 15 + 23</code>.
						</span>
					</label>

					<div class="mt-4 grid gap-4 sm:grid-cols-3">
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
							>Tool link <span class="font-normal text-[#666]">(recommended)</span>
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

					<div class="mt-4 flex flex-wrap items-center gap-4">
						<button
							type="submit"
							class="border border-[#333] bg-[#e7e7e2] px-4 py-2 text-sm font-bold shadow-[inset_0_1px_white] hover:bg-[#d8d8d2]"
							>Verify and publish</button
						>
					</div>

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
					{#if form?.kind === 'identity' && 'lines' in form && form.lines?.length}
						<div class="mt-3 max-h-[28rem] overflow-auto border border-[#aaa]">
							<table class="w-full border-collapse text-sm">
								<thead>
									<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
										<th class="w-10 border-r border-[#bbb] px-2 py-1.5 font-bold">#</th>
										<th class="border-r border-[#bbb] px-3 py-1.5 font-bold">Identity</th>
										<th class="w-[22rem] px-3 py-1.5 font-bold">Result</th>
									</tr>
								</thead>
								<tbody>
									{#each form.lines as line, index (index)}
										<tr class="border-b border-[#ddd] align-top last:border-b-0">
											<td class="border-r border-[#ddd] px-2 py-1.5 text-[#666]">{index + 1}</td>
											<td
												class="border-r border-[#ddd] px-3 py-1.5 font-mono text-xs leading-5 break-words"
												>{line.text}</td
											>
											<td class="px-3 py-1.5 leading-5">
												{#if line.added.length}
													<span class="font-bold text-[#235a23]">Added</span> to
													{#each line.added as category, position (category.path)}{position
															? ', '
															: ''}<a href={category.path} class="text-[#0645ad] hover:underline"
															>{category.name}</a
														>{/each}
												{:else}
													<span class="font-bold text-[#8a2020]">Not added</span>
												{/if}
												{#each line.notes as text (text)}
													<span class="block text-xs text-[#555]"
														>{text[0].toUpperCase()}{text.slice(1)}</span
													>
												{/each}
											</td>
										</tr>
									{/each}
								</tbody>
							</table>
						</div>
					{/if}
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
