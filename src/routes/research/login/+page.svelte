<script lang="ts">
	let { data, form } = $props();
</script>

<svelte:head>
	<title>Editor sign-in — Equal Sums of Powers</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div class="max-w-xl">
	<h1 class="font-serif text-3xl font-bold">Editor sign-in</h1>
	{#if data.editor}
		<p class="mt-3 text-sm">
			You are signed in as <b>{data.editor.name}</b>.
		</p>
	{:else}
		<p class="mt-3 text-sm leading-6 text-[#444]">
			Research notes are written by invited editors. If you were given an access token, paste it
			here. To become an editor, write to Joris Perrenet at
			<a href="mailto:joris.perrenet%2Bpowersums@gmail.com" class="text-[#0645ad] hover:underline"
				>joris.perrenet@gmail.com</a
			>.
		</p>
		<form method="POST" action="?/login" class="mt-5 border border-[#aaa] bg-white p-5">
			<label class="block text-sm font-bold" for="token">Access token</label>
			<input
				id="token"
				name="token"
				type="password"
				autocomplete="off"
				required
				class="mt-1 w-full border border-[#999] px-2 py-1.5 font-mono text-sm"
			/>
			{#if form?.message}
				<p class="mt-2 text-sm text-[#a40000]" role="alert">{form.message}</p>
			{/if}
			<button class="mt-4 cursor-pointer bg-[#202020] px-4 py-1.5 text-sm text-white"
				>Sign in</button
			>
		</form>
	{/if}
</div>
