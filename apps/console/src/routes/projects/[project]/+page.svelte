<script lang="ts">
	import { m } from '#lib/paraglide/messages.js';
	import { buildTree, flatten } from '#lib/outline.js';
	import { contactRoleLabel, nodeStatusLabel, projectStatusLabel } from '#lib/labels.js';

	let { data } = $props();
	const p = $derived(data.project);
	const rows = $derived(flatten(buildTree(data.outline)));
</script>

<a href="/projects" class="text-sm text-muted">← {m.nav_my_projects()}</a>
<header class="my-3">
	<h1 class="text-2xl font-semibold">{p.title}</h1>
	<p class="text-muted">{p.address_text} · {projectStatusLabel(p.status)} · {contactRoleLabel(p.my_role)}</p>
	<a class="btn text-sm" href="/projects/{p.id}/export.pdf" download data-sveltekit-reload>{m.export_pdf()}</a>
	{#if p.starts_on}<p class="text-sm">{p.starts_on} – {p.ends_on ?? ''}</p>{/if}
</header>
<h2 class="mb-2 text-lg font-semibold">{m.outline()}</h2>
<ul class="card space-y-1">
	{#each rows as n (n.id)}
		<li class="flex gap-2" style="padding-left: {n.depth * 1.5}rem">
			<span class={n.status === 'done' ? 'text-ok' : ''}>●</span>
			<span class="flex-1">{n.title}</span>
			<span class="text-xs text-muted">{nodeStatusLabel(n.status)}</span>
		</li>
	{:else}
		<li class="text-muted">{m.outline_empty()}</li>
	{/each}
</ul>
