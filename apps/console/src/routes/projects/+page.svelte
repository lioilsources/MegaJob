<script lang="ts">
	import { m } from '#lib/paraglide/messages.js';
	import { contactRoleLabel, projectStatusLabel } from '#lib/labels.js';

	let { data } = $props();
</script>

<h1 class="mb-4 text-xl font-semibold">{m.nav_my_projects()}</h1>
<ul class="space-y-2">
	{#each data.projects as p (p.id)}
		<li class="card flex items-center gap-3">
			<a href="/projects/{p.id}" class="flex-1 font-medium">{p.title}</a>
			<span class="text-sm text-muted">{p.address_text}</span>
			<span class="chip">{projectStatusLabel(p.status)}</span>
			<span class="text-xs text-muted">{contactRoleLabel(p.my_role)}</span>
		</li>
	{:else}
		<li class="text-muted">{m.my_projects_empty()}</li>
	{/each}
</ul>
