<script lang="ts">
	import { formatDateTime } from '$lib/dates';
	import { resolve } from '$app/paths';

	let { data } = $props();

	const slug = $derived(data.post.slug);
	const changed = $derived(data.diff.filter((line) => line.type !== 'same').length);
</script>

<svelte:head>
	<title>Revision of “{data.revision.title}” — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<p class="text-sm">
	<a href="{resolve(`/research/${slug}/`)}history/" class="text-[#0645ad] hover:underline"
		>← History</a
	>
</p>
<h1 class="mt-2 font-serif text-2xl font-bold">{data.revision.title}</h1>
<p class="mt-1 text-sm text-[#444]">
	Version saved {formatDateTime(data.revision.created_at)} UTC by {data.revision.author_name}{data
		.revision.comment
		? `: ${data.revision.comment}`
		: ''}.
	{#if data.isCurrent}This is the current version.{/if}
</p>
{#if data.editor && !data.isCurrent}
	<form method="POST" action="?/restore" class="mt-3">
		<button class="cursor-pointer border border-[#555] bg-white px-3 py-1 text-sm"
			>Restore this version</button
		>
		<span class="ml-2 text-xs text-[#555]">Saves it as a new revision; nothing is deleted.</span>
	</form>
{/if}

<h2 class="mt-6 text-xs font-bold tracking-wider text-[#555] uppercase">
	{data.hasPrevious ? `Changes from the previous version (${changed} lines)` : 'First version'}
</h2>
<div class="mt-2 overflow-x-auto border border-[#aaa] bg-white font-mono text-xs leading-5">
	{#each data.diff as line, index (index)}
		<div
			class="px-3 whitespace-pre-wrap {line.type === 'added'
				? 'bg-[#e3f1e7]'
				: line.type === 'removed'
					? 'bg-[#fbe6e6] line-through decoration-[#a40000]/40'
					: ''}"
		>
			<span class="inline-block w-3 text-[#777] select-none"
				>{line.type === 'added' ? '+' : line.type === 'removed' ? '−' : ' '}</span
			>{line.text || ' '}
		</div>
	{/each}
</div>
