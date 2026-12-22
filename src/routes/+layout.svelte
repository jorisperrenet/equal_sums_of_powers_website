<script lang="ts">
	import { beforeNavigate } from '$app/navigation';
	import './layout.css';

	let { children } = $props();

	// Research pages must be loaded in full: their titles and text are put into
	// the HTML by the server (src/hooks.server.ts) and are not part of the page
	// data, so an in-page navigation would show them empty. Links inside the
	// research section already reload; this covers every link that leads there.
	beforeNavigate((navigation) => {
		const to = navigation.to?.url;
		if (!to || navigation.willUnload) return;
		if (
			(navigation.type === 'link' || navigation.type === 'goto') &&
			to.pathname.startsWith('/research/')
		) {
			navigation.cancel();
			location.href = to.href;
		}
	});
</script>

<svelte:head>
	<link rel="icon" href="/favicon.png" type="image/png" />
	<meta name="theme-color" content="#f7f7f3" />
</svelte:head>
{@render children()}
