<script lang="ts">
	import './layout.css';
	import { m } from '#lib/paraglide/messages.js';
	import { getLocale, locales, setLocale } from '#lib/paraglide/runtime.js';

	let { data, children } = $props();
</script>

<svelte:head><title>{m.app_name()}</title></svelte:head>

<div class="min-h-screen bg-fill text-ink">
	<header class="flex items-center gap-4 border-b border-line bg-white px-6 py-3">
		<a href="/" class="font-semibold">{m.app_name()}</a>
		{#if data.me}
			<a href="/w" class="text-sm">{m.nav_workspaces()}</a>
			<a href="/projects" class="text-sm">{m.nav_my_projects()}</a>
		{/if}
		<span class="flex-1"></span>
		{#each locales as l (l)}
			<button
				class="text-xs uppercase {l === getLocale() ? 'font-bold' : 'text-muted'}"
				onclick={() => setLocale(l)}>{l}</button
			>
		{/each}
		{#if data.me}
			<a href="/me" class="text-sm text-muted" title={m.nav_profile()}>{data.me.name || data.me.phone || data.me.email}</a>
			<form method="POST" action="/logout"><button class="btn">{m.logout()}</button></form>
		{/if}
	</header>
	<main class="mx-auto max-w-5xl p-6">
		{@render children()}
	</main>
</div>
