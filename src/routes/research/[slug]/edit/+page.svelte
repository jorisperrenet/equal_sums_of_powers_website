<script lang="ts">
	import { resolve } from '$app/paths';
	import PostEditor from '$lib/components/PostEditor.svelte';

	let { data, form } = $props();

	const values = $derived(form?.values ?? data.values);
	const baseRevision = $derived(
		form && 'baseRevision' in form ? form.baseRevision : data.baseRevision
	);
</script>

<svelte:head>
	<title>Edit: {data.values.title} — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<p class="text-sm">
	<a href={resolve(`/research/${data.post.slug}/`)} class="text-[#0645ad] hover:underline"
		>← Back to the page</a
	>
</p>
<h1 class="mt-2 font-serif text-3xl font-bold">Edit</h1>
<p class="mt-1 text-sm text-[#444]">
	Saving creates a new revision. Earlier versions stay in the page's public history.
</p>
{#if form?.message}
	<p class="mt-3 border border-[#a40000] bg-white px-3 py-2 text-sm text-[#a40000]" role="alert">
		{form.message}
	</p>
{/if}
<form method="POST" class="mt-5">
	<input type="hidden" name="baseRevision" value={baseRevision} />
	{#key form}
		<PostEditor
			{values}
			bodyLimit={data.bodyLimit}
			requireSources={data.post.kind === 'note'}
			submitLabel="Save revision"
		/>
	{/key}
</form>
