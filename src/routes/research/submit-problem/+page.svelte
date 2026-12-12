<script lang="ts">
	import { resolve } from '$app/paths';
	import { renderMarkdown } from '$lib/markdown';

	let { form } = $props();

	// svelte-ignore state_referenced_locally
	let body = $state(form && 'values' in form ? (form.values?.body ?? '') : '');
	const preview = $derived(renderMarkdown(body).html);
	const values = $derived(form && 'values' in form ? form.values : undefined);
</script>

<svelte:head>
	<title>Submit an open problem — Equal Sums of Powers</title>
	<meta
		name="description"
		content="Post an unsolved question about equal sums of like powers for others to work on."
	/>
</svelte:head>

<div class="max-w-5xl">
	<h1 class="font-serif text-3xl font-bold">Submit an open problem</h1>
	{#if form && 'submitted' in form}
		<p class="mt-4 border border-[#1d6b3a] bg-white px-4 py-3 text-sm">
			Thank you. Your problem has been received and will appear on the
			<a href={resolve('/research/')} class="text-[#0645ad] hover:underline">research page</a>
			once an editor has reviewed it.
		</p>
	{:else}
		<p class="mt-2 max-w-3xl text-sm leading-6 text-[#444]">
			Anyone can post an unsolved question about equal sums of like powers. State it precisely, say
			what is already known, and link to where it has been discussed. An editor reviews each
			submission before it is shown, and you are credited by name.
		</p>
		{#if form?.message}
			<p
				class="mt-3 border border-[#a40000] bg-white px-3 py-2 text-sm text-[#a40000]"
				role="alert"
			>
				{form.message}
			</p>
		{/if}
		<form method="POST" class="mt-5 grid gap-6 lg:grid-cols-2">
			<div class="min-w-0 space-y-4">
				<div>
					<label class="block text-sm font-bold" for="problem-name">Your name</label>
					<input
						id="problem-name"
						name="name"
						value={values?.name ?? ''}
						required
						maxlength="80"
						class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 text-sm"
					/>
				</div>
				<div>
					<label class="block text-sm font-bold" for="problem-title"
						>The question, in one line</label
					>
					<input
						id="problem-title"
						name="title"
						value={values?.title ?? ''}
						required
						maxlength="200"
						class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 text-sm"
					/>
				</div>
				<div>
					<label class="block text-sm font-bold" for="problem-body">Details</label>
					<p class="text-xs text-[#555]">
						Markdown, with formulas between dollar signs: <code>$a^6+b^6+c^6=d^6+e^6+f^6+g^6$</code
						>. Up to 20,000 characters.
					</p>
					<textarea
						id="problem-body"
						name="body"
						bind:value={body}
						required
						rows="12"
						class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
					></textarea>
				</div>
				<div>
					<label class="block text-sm font-bold" for="problem-sources">Sources and links</label>
					<textarea
						id="problem-sources"
						name="sources"
						rows="3"
						class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
						>{values?.sources ?? ''}</textarea
					>
				</div>
				<label class="absolute -left-[9999px]" aria-hidden="true"
					>Website<input name="website" tabindex="-1" autocomplete="off" /></label
				>
				<button class="cursor-pointer bg-[#202020] px-4 py-1.5 text-sm text-white"
					>Submit for review</button
				>
			</div>
			<div class="min-w-0">
				<p class="text-sm font-bold">Preview</p>
				<!-- eslint-disable-next-line svelte/no-at-html-tags -->
				<div class="prose-research mt-1 border border-[#aaa] bg-white p-4">{@html preview}</div>
			</div>
		</form>
	{/if}
</div>
