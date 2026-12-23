import { createHash } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { defineConfig } from 'vitest/config';
import tailwindcss from '@tailwindcss/vite';
import adapter from '@sveltejs/adapter-cloudflare';
import { sveltekit } from '@sveltejs/kit/vite';

// A fingerprint of the server-side code, for the keys of cached query results
// (src/lib/server/cache.ts). A cached result stays valid across deploys as long
// as the code that produced and reads it is the same, so the fingerprint covers
// every TypeScript file under src and nothing else: a deploy that changes only
// markup or styles keeps the cache, one that changes a query or a type starts a
// new one.
function dataShape() {
	const hash = createHash('sha256');
	const walk = (directory: string) => {
		for (const entry of readdirSync(directory, { withFileTypes: true }).sort((left, right) =>
			left.name.localeCompare(right.name)
		)) {
			const path = join(directory, entry.name);
			if (entry.isDirectory()) walk(path);
			else if (/\.ts$/.test(entry.name) && !/\.(spec|test|d)\.ts$/.test(entry.name)) {
				hash.update(path).update(readFileSync(path));
			}
		}
	};
	walk('src');
	return hash.digest('hex').slice(0, 12);
}

export default defineConfig({
	define: { __DATA_SHAPE__: JSON.stringify(dataShape()) },
	plugins: [
		tailwindcss(),
		sveltekit({
			compilerOptions: {
				// Force runes mode for the project, except for libraries. Can be removed in svelte 6.
				runes: ({ filename }) =>
					filename.split(/[/\\]/).includes('node_modules') ? undefined : true
			},
			adapter: adapter()
		})
	],
	// Modules built into the Workers runtime (used for notification email).
	build: { rollupOptions: { external: [/^cloudflare:/] } },
	test: {
		expect: { requireAssertions: true },
		projects: [
			{
				extends: './vite.config.ts',
				test: {
					name: 'server',
					environment: 'node',
					include: ['src/**/*.{test,spec}.{js,ts}'],
					exclude: ['src/**/*.svelte.{test,spec}.{js,ts}']
				}
			}
		]
	}
});
