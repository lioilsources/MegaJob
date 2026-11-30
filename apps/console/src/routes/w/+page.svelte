<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';
	import { memberRoleLabel } from '#lib/labels.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
</script>

<h1 class="mb-4 text-xl font-semibold">{m.nav_workspaces()}</h1>
<ul class="mb-6 space-y-2">
	{#each data.workspaces as w (w.id)}
		<li class="card flex justify-between">
			<a href="/w/{w.id}" class="font-medium">{w.name}</a>
			<span class="text-sm text-muted">{memberRoleLabel(w.role)}</span>
		</li>
	{:else}
		<li class="text-muted">{m.workspaces_empty()}</li>
	{/each}
</ul>
<form method="POST" action="?/create" use:enhance class="card flex items-end gap-2">
	<input type="hidden" name="key" value={k} />
	<label class="flex-1">
		<span class="label">{m.workspace_new()}</span>
		<input class="input w-full" name="name" required maxlength="200" />
	</label>
	<button class="btn-primary">{m.create()}</button>
</form>
{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
