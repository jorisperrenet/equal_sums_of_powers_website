<script lang="ts">
	import { resolve } from '$app/paths';
	import { renderMarkdown } from '$lib/markdown';
	import { familyMarkdown } from '$lib/parameterization';

	let { form, data } = $props();

	// What was sent, when the form comes back with a message.
	// svelte-ignore state_referenced_locally
	const sent = form && 'values' in form ? form.values : undefined;
	let conditions = $state(sent?.conditions ?? '');
	let identity = $state(sent?.identity ?? '');
	let note = $state(sent?.note ?? '');
	let credit = $state(sent?.credit ?? '');
	let year = $state(sent?.year ?? '');
	let sources = $state(sent?.sources ?? '');
	const preview = $derived(
		identity.trim()
			? renderMarkdown(
					familyMarkdown({ conditions, identity, note, credit, year }) +
						(sources.trim() ? `\n\n**Sources.**\n\n${sources.trim()}` : '')
				).html
			: ''
	);
	const field = 'mt-1 w-full border border-[#999] bg-white px-2 py-1.5 text-sm';
	const mono = `${field} font-mono leading-5`;
</script>

<!-- The preview is HTML produced by the Markdown renderer, which escapes what is typed. -->
<!-- eslint-disable svelte/no-at-html-tags -->

<svelte:head>
	<title>Add a parameterization — Equal Sums of Powers</title>
	<meta
		name="description"
		content="Send in an infinite family of equal sums of like powers: a polynomial identity, or one that holds on a conic, a Pell equation or an elliptic curve."
	/>
</svelte:head>

<div class="max-w-5xl">
	<p class="text-sm">
		<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
			>Parameterizations</a
		>
	</p>
	<h1 class="font-serif text-3xl font-bold">Add a parameterization</h1>
	{#if form && 'submitted' in form}
		<p class="mt-4 border border-[#1d6b3a] bg-white px-4 py-3 text-sm">
			Thank you. The family has been received and will appear with its
			<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
				>category</a
			>
			once an editor has reviewed it.
		</p>
	{:else}
		<p class="mt-2 max-w-3xl text-sm leading-6 text-[#444]">
			A parameterization is an identity that gives infinitely many solutions: in free parameters, or
			on a conic, a Pell equation or an elliptic curve with infinitely many rational points. Give
			the identity, its conditions, who found it and where it is published, and one solution it
			produces. The site checks that solution; an editor checks the identity before it is shown.
		</p>
		{#if data.editor}
			<p class="mt-2 max-w-3xl border border-[#888] bg-white px-3 py-2 text-sm">
				Signed in as {data.editor.name}: the family becomes a draft page of yours. On that page you
				can add further shapes, edit the text and publish it.
			</p>
		{/if}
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
				{#if !data.editor}
					<div>
						<label class="block text-sm font-bold" for="family-name">Your name</label>
						<input
							id="family-name"
							name="name"
							value={sent?.name ?? ''}
							required
							maxlength="80"
							class={field}
						/>
					</div>
				{/if}
				<div>
					<label class="block text-sm font-bold" for="family-title">Name of the family</label>
					<p class="text-xs text-[#555]">Usually its discoverer and its shape: Sastry (5, 1, 5).</p>
					<input
						id="family-title"
						name="title"
						value={sent?.title ?? ''}
						required
						maxlength="160"
						class={field}
					/>
				</div>
				<fieldset>
					<legend class="text-sm font-bold">Kind</legend>
					<label class="mt-1 block text-sm">
						<input
							type="radio"
							name="grade"
							value="family"
							required
							checked={sent?.grade === 'family'}
						/>
						Parametric: free parameters, a conic or a Pell equation
					</label>
					<label class="block text-sm">
						<input
							type="radio"
							name="grade"
							value="elliptic"
							checked={sent?.grade === 'elliptic'}
						/>
						On an elliptic curve with infinitely many rational points
					</label>
				</fieldset>
				<div>
					<label class="block text-sm font-bold" for="family-conditions">Conditions</label>
					<p class="text-xs text-[#555]">
						TeX without dollar signs: <code>u^2+uv+v^2=7w^2</code>. Leave empty for free parameters.
					</p>
					<textarea
						id="family-conditions"
						name="conditions"
						bind:value={conditions}
						rows="2"
						class={mono}></textarea>
				</div>
				<div>
					<label class="block text-sm font-bold" for="family-identity">Identity</label>
					<p class="text-xs text-[#555]">
						TeX without dollar signs, with the powers it holds for. Up to 12,000 characters.
					</p>
					<textarea
						id="family-identity"
						name="identity"
						bind:value={identity}
						required
						rows="6"
						class={mono}></textarea>
				</div>
				<div>
					<label class="block text-sm font-bold" for="family-note">Remarks</label>
					<p class="text-xs text-[#555]">
						Markdown, with formulas between dollar signs: the trivial cases to avoid, the curve and
						a point of infinite order, how the family was found.
					</p>
					<textarea id="family-note" name="note" bind:value={note} rows="5" class={mono}></textarea>
				</div>
				<div class="grid gap-4 sm:grid-cols-[1fr_9rem]">
					<div>
						<label class="block text-sm font-bold" for="family-credit">Found by</label>
						<input
							id="family-credit"
							name="credit"
							bind:value={credit}
							maxlength="300"
							class={field}
						/>
					</div>
					<div>
						<label class="block text-sm font-bold" for="family-year">Year</label>
						<input id="family-year" name="year" bind:value={year} maxlength="120" class={field} />
					</div>
				</div>
				<div>
					<label class="block text-sm font-bold" for="family-sources">Sources and links</label>
					<textarea
						id="family-sources"
						name="sources"
						bind:value={sources}
						required
						rows="2"
						class={mono}></textarea>
				</div>
				<fieldset class="border border-[#aaa] bg-white p-3">
					<legend class="px-1 text-sm font-bold">One solution from the family</legend>
					<p class="text-xs text-[#555]">
						In positive whole numbers, with no term on both sides. It decides where the family is
						shown: with the category of each power, and with this list of powers on the Multigrade
						page. Powers that hold only after some terms get a minus sign come last, after one ±: 2,
						4, 6; ±1, 3, with one choice of signs for all of them.
					</p>
					<label class="mt-2 block text-sm" for="family-powers">Powers it holds for</label>
					<input
						id="family-powers"
						name="powers"
						value={sent?.powers ?? ''}
						required
						placeholder="2, 4, 6"
						class={field}
					/>
					<label class="mt-2 block text-sm" for="family-left">Terms of one side</label>
					<input
						id="family-left"
						name="left"
						value={sent?.left ?? ''}
						required
						placeholder="2, 16, 21, 25"
						class={mono}
					/>
					<label class="mt-2 block text-sm" for="family-right">Terms of the other side</label>
					<input
						id="family-right"
						name="right"
						value={sent?.right ?? ''}
						required
						placeholder="5, 14, 23, 24"
						class={mono}
					/>
				</fieldset>
				<label class="absolute -left-[9999px]" aria-hidden="true"
					>Website<input name="website" tabindex="-1" autocomplete="off" /></label
				>
				<button class="cursor-pointer bg-[#202020] px-4 py-1.5 text-sm text-white"
					>{data.editor ? 'Create the draft' : 'Submit for review'}</button
				>
			</div>
			<div class="min-w-0">
				<p class="text-sm font-bold">Preview</p>
				<div class="prose-research family-text mt-1 border border-[#aaa] bg-white p-4">
					{@html preview}
				</div>
			</div>
		</form>
	{/if}
</div>
