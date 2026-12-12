<script lang="ts">
	import { formatDateTime } from '$lib/dates';
	import { resolve } from '$app/paths';

	let { data } = $props();

	const slug = $derived(data.post.slug);
	const title = $derived(data.revisions[0]?.title ?? slug);
</script>

<svelte:head>
	<title>History of “{title}” — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<p class="text-sm">
	<a href={resolve(`/research/${slug}/`)} class="text-[#0645ad] hover:underline">← {title}</a>
</p>
<h1 class="mt-2 font-serif text-3xl font-bold">History</h1>
<p class="mt-1 text-sm text-[#444]">
	Every saved version of this page, newest first. Times are in UTC.
</p>
<div class="mt-4 overflow-x-auto border border-[#aaa] bg-white">
	<table class="w-full min-w-[640px] border-collapse text-sm">
		<thead>
			<tr class="border-b border-[#888] bg-[#e5e5e0] text-left">
				<th class="px-3 py-1.5 font-bold">Saved</th>
				<th class="px-3 py-1.5 font-bold">By</th>
				<th class="px-3 py-1.5 font-bold">Summary</th>
				<th class="px-3 py-1.5 text-right font-bold">Size</th>
				<th class="px-3 py-1.5 text-right font-bold">Change</th>
			</tr>
		</thead>
		<tbody>
			{#each data.revisions as revision, index (revision.id)}
				{@const previous = data.revisions[index + 1]}
				{@const delta = previous ? revision.size - previous.size : revision.size}
				<tr class="border-b border-[#ddd] last:border-b-0 even:bg-[#f7f7f4]">
					<td class="px-3 py-2 whitespace-nowrap">
						<a
							href="{resolve(`/research/${slug}/`)}history/{revision.id}/"
							class="text-[#0645ad] hover:underline">{formatDateTime(revision.created_at)}</a
						>
						{#if revision.id === data.post.current_revision_id}
							<span class="ml-1 text-xs text-[#555]">(current)</span>
						{/if}
					</td>
					<td class="px-3 py-2">{revision.author_name}</td>
					<td class="px-3 py-2 text-[#444]">{revision.comment}</td>
					<td class="px-3 py-2 text-right tabular-nums">{revision.size.toLocaleString('en')}</td>
					<td
						class="px-3 py-2 text-right tabular-nums {delta < 0
							? 'text-[#a40000]'
							: 'text-[#1d6b3a]'}">{delta > 0 ? '+' : ''}{delta.toLocaleString('en')}</td
					>
				</tr>
			{/each}
		</tbody>
	</table>
</div>
