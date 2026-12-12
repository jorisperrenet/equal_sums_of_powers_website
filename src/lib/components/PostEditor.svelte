<script lang="ts">
	import { renderMarkdown, renderTitle } from '$lib/markdown';

	type Values = {
		title: string;
		body: string;
		sources: string;
		further: string;
		comment: string;
		categories: string;
	};

	let {
		values,
		bodyLimit,
		requireSources = false,
		showComment = true,
		submitLabel = 'Save'
	}: {
		values: Values;
		bodyLimit: number;
		requireSources?: boolean;
		showComment?: boolean;
		submitLabel?: string;
	} = $props();

	// The form starts from the saved values and is then edited freely.
	// svelte-ignore state_referenced_locally
	let title = $state(values.title);
	// svelte-ignore state_referenced_locally
	let body = $state(values.body);
	// svelte-ignore state_referenced_locally
	let sources = $state(values.sources);
	// svelte-ignore state_referenced_locally
	let further = $state(values.further);

	const preview = $derived(renderMarkdown(body).html);
	const sourcesPreview = $derived(renderMarkdown(sources).html);
	const furtherPreview = $derived(renderMarkdown(further).html);
	const tooLong = $derived(body.length > bodyLimit);
</script>

<div class="grid gap-6 lg:grid-cols-2">
	<div class="min-w-0 space-y-4">
		<div>
			<label class="block text-sm font-bold" for="post-title">Title</label>
			<input
				id="post-title"
				name="title"
				bind:value={title}
				required
				maxlength="200"
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 text-sm"
			/>
		</div>
		<div>
			<label class="block text-sm font-bold" for="post-body">Text</label>
			<p class="text-xs text-[#555]">
				Markdown. Formulas go between dollar signs: <code>$a^4+b^4=c^4+d^4$</code>, or
				<code>$$…$$</code> on separate lines for a displayed formula. Code goes in fenced blocks
				(three backticks). A hover note is written
				<code>[1988]&#123;found 1986–87&#125;</code>: the text in braces shows when the reader
				points at the date.
			</p>
			<textarea
				id="post-body"
				name="body"
				bind:value={body}
				required
				rows="22"
				spellcheck="true"
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
			></textarea>
			<p class="text-xs {tooLong ? 'font-bold text-[#a40000]' : 'text-[#555]'}">
				{body.length.toLocaleString('en')} of {bodyLimit.toLocaleString('en')} characters
			</p>
		</div>
		<div>
			<label class="block text-sm font-bold" for="post-sources"
				>Sources and credits{requireSources ? ' (required)' : ''}</label
			>
			<p class="text-xs text-[#555]">
				One per line as a Markdown list: authors, title, year, link. Name the people whose results
				the text uses.
			</p>
			<textarea
				id="post-sources"
				name="sources"
				bind:value={sources}
				rows="6"
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
			></textarea>
		</div>
		<div>
			<label class="block text-sm font-bold" for="post-further">Further reading</label>
			<p class="text-xs text-[#555]">
				OEIS sequences, related threads, papers and follow-up notes, as a Markdown list.
			</p>
			<textarea
				id="post-further"
				name="further"
				bind:value={further}
				rows="4"
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
			></textarea>
		</div>
		<div>
			<label class="block text-sm font-bold" for="post-categories">Related categories</label>
			<p class="text-xs text-[#555]">
				Optional. Category ids separated by spaces, for example <code>6-3-4 6-3-3</code>.
			</p>
			<input
				id="post-categories"
				name="categories"
				value={values.categories}
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm"
			/>
		</div>
		{#if showComment}
			<div>
				<label class="block text-sm font-bold" for="post-comment">Edit summary</label>
				<input
					id="post-comment"
					name="comment"
					value={values.comment}
					maxlength="300"
					placeholder="What changed, in a few words"
					class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 text-sm"
				/>
			</div>
		{/if}
		<button
			class="cursor-pointer bg-[#202020] px-4 py-1.5 text-sm text-white disabled:opacity-50"
			disabled={tooLong}>{submitLabel}</button
		>
	</div>
	<div class="min-w-0">
		<p class="text-sm font-bold">Preview</p>
		<div class="mt-1 border border-[#aaa] bg-white p-4">
			<!-- eslint-disable-next-line svelte/no-at-html-tags -->
			<h1 class="font-serif text-2xl font-bold">{@html renderTitle(title || 'Untitled')}</h1>
			<!-- eslint-disable-next-line svelte/no-at-html-tags -->
			<div class="prose-research mt-3">{@html preview}</div>
			{#if sources.trim()}
				<h2 class="mt-5 text-xs font-bold tracking-wider text-[#555] uppercase">
					Sources and credits
				</h2>
				<!-- eslint-disable-next-line svelte/no-at-html-tags -->
				<div class="prose-research mt-1">{@html sourcesPreview}</div>
			{/if}
			{#if further.trim()}
				<h2 class="mt-5 text-xs font-bold tracking-wider text-[#555] uppercase">Further reading</h2>
				<!-- eslint-disable-next-line svelte/no-at-html-tags -->
				<div class="prose-research mt-1">{@html furtherPreview}</div>
			{/if}
		</div>
	</div>
</div>
