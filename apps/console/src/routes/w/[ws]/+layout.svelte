<script lang="ts">
	import { page } from '$app/state';
	import { m } from '#lib/paraglide/messages.js';

	let { data, children } = $props();
	const base = $derived(`/w/${data.ws.id}`);
	const tabs = $derived([
		{ href: base, label: m.nav_projects() },
		{ href: `${base}/board`, label: m.nav_board() },
		{ href: `${base}/network`, label: m.nav_network() },
		{ href: `${base}/sites`, label: m.nav_sites() },
		...(data.manager ? [{ href: `${base}/audit`, label: m.nav_audit() }] : [])
	]);
</script>

<div class="mb-4 flex items-center gap-4">
	<h1 class="text-xl font-semibold">{data.ws.name}</h1>
	{#each tabs as t (t.href)}
		<a
			href={t.href}
			class="text-sm {page.url.pathname === t.href ? 'font-semibold text-primary' : ''}">{t.label}</a
		>
	{/each}
	{#if data.ws.role === 'owner'}
		<span class="flex-1"></span>
		<a class="btn text-sm" href="{base}/export" download data-sveltekit-reload>{m.export_workspace()}</a>
	{/if}
</div>
{@render children()}
