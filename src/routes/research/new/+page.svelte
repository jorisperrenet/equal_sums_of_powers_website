<script lang="ts">
	import PostEditor from '$lib/components/PostEditor.svelte';

	let { data, form } = $props();

	const values = $derived(
		form?.values ?? {
			title: '',
			body: '',
			sources: '',
			further: '',
			comment: '',
			categories: '',
			slug: ''
		}
	);
</script>

<svelte:head>
	<title>New {data.kindLabel.toLowerCase()} — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<h1 class="font-serif text-3xl font-bold">New {data.kindLabel.toLowerCase()}</h1>
<p class="mt-1 text-sm text-[#444]">
	It is saved as a draft that only editors can see. Publish it from its page when it is ready.
</p>
{#if form?.message}
	<p class="mt-3 border border-[#a40000] bg-white px-3 py-2 text-sm text-[#a40000]" role="alert">
		{form.message}
	</p>
{/if}
<form method="POST" class="mt-5">
	<div class="mb-4 max-w-xl">
		<label class="block text-sm font-bold" for="post-slug">Address</label>
		<p class="text-xs text-[#555]">
			Lowercase letters, digits and hyphens; left empty, it is made from the title. It cannot be
			changed later.
		</p>
		<div class="mt-1 flex items-center gap-1 text-sm">
			<span class="text-[#555]">/research/</span>
			<input
				id="post-slug"
				name="slug"
				value={values.slug}
				maxlength="80"
				class="w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm"
			/>
		</div>
	</div>
	{#key form}
		<PostEditor
			{values}
			bodyLimit={data.bodyLimit}
			showComment={false}
			submitLabel="Save as draft"
		/>
	{/key}
</form>
