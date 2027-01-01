<script lang="ts">
	import { resolve } from '$app/paths';

	let { data, form } = $props();
	const values = $derived(form && 'values' in form ? form.values : data.values);
	const example =
		'5 | 107 | 7, 43, 57, 80, 100\n\n5 | 12, 38 | 5, 13, 25, 37\nFor $0<(a/b)^5<25$ one term is negative …';
</script>

<svelte:head>
	<title>Grade and shapes — {data.title} — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div class="max-w-4xl">
	<p class="text-sm">
		<a href={resolve('/research/parameterizations/')} class="text-[#0645ad] hover:underline"
			>Parameterizations</a
		>
		<span class="text-[#777]">›</span>
		<a href={resolve(`/research/${data.slug}/`)} class="text-[#0645ad] hover:underline"
			>{data.title}</a
		>
	</p>
	<h1 class="mt-1 font-serif text-3xl font-bold">Grade and shapes</h1>
	<p class="mt-2 max-w-3xl text-sm leading-6 text-[#444]">
		{#if data.isParameterization}
			This page is a parameterization. Its text is edited like that of any research page; here are
			its kind and the shapes it gives solutions of, which decide where it is shown.
		{:else}
			This page is an ordinary research note. Saving a kind and at least one shape makes it a
			parameterization: it is then listed with the parameterizations and shown with the categories
			and lists of powers of its shapes.
		{/if}
	</p>
	{#if form?.message}
		<p class="mt-3 border border-[#a40000] bg-white px-3 py-2 text-sm text-[#a40000]" role="alert">
			{form.message}
		</p>
	{/if}
	<form method="POST" action="?/save" class="mt-5 space-y-4">
		<fieldset>
			<legend class="text-sm font-bold">Kind</legend>
			<label class="mt-1 block text-sm">
				<input
					type="radio"
					name="grade"
					value="family"
					required
					checked={values.grade === 'family'}
				/>
				Parametric: free parameters, a conic or a Pell equation
			</label>
			<label class="block text-sm">
				<input type="radio" name="grade" value="elliptic" checked={values.grade === 'elliptic'} />
				On an elliptic curve with infinitely many rational points
			</label>
		</fieldset>
		<div>
			<label class="block text-sm font-bold" for="shapes">Shapes</label>
			<p class="max-w-3xl text-xs leading-5 text-[#555]">
				One block per shape, with an empty line between blocks. The first line of a block is
				<code>powers | terms of one side | terms of the other</code>: a solution from the family in
				positive whole numbers, which is checked. A power that holds only after some terms get a
				minus sign comes last, after one ±: <code>2, 4, 6; ±1, 3</code>, where one choice of signs
				must serve all the ± powers together. Lines after it are the text shown for that shape
				(Markdown with formulas between dollar signs), for instance the identity with its terms on
				the sides of that shape. A category (k, m, n) shows the family when a shape has m against n
				terms and k among its powers. A shape the family reaches at finitely many parameter values
				only, where a term vanishes or cancels, gets <code>| finite</code> at the end of its first line:
				it is shown on this page of the family and marks no category or grid.
			</p>
			<textarea
				id="shapes"
				name="shapes"
				rows="16"
				required
				class="mt-1 w-full border border-[#999] bg-white px-2 py-1.5 font-mono text-sm leading-5"
				placeholder={example}>{values.shapes}</textarea
			>
		</div>
		<button class="cursor-pointer bg-[#202020] px-4 py-1.5 text-sm text-white">Save</button>
	</form>
	{#if data.isParameterization}
		<form
			method="POST"
			action="?/remove"
			class="mt-6 border-t border-[#aaa] pt-3"
			onsubmit={(event) => {
				if (!confirm('Make this an ordinary research note again? Its shapes are removed.'))
					event.preventDefault();
			}}
		>
			<button class="cursor-pointer border border-[#a40000] px-4 py-1.5 text-sm text-[#a40000]"
				>No longer a parameterization</button
			>
		</form>
	{/if}
</div>
