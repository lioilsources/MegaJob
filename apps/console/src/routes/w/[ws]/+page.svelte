<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';
	import { projectStatusLabel } from '#lib/labels.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
</script>

<ul class="mb-6 space-y-2">
	{#each data.projects as p (p.id)}
		<li class="card flex items-center gap-3">
			<a href="/w/{data.ws.id}/projects/{p.id}" class="flex-1 font-medium">{p.title}</a>
			<span class="text-sm text-muted">{p.address_text}</span>
			<span class="chip">{projectStatusLabel(p.status)}</span>
			{#if p.starts_on}<span class="text-sm">{p.starts_on} – {p.ends_on ?? ''}</span>{/if}
		</li>
	{:else}
		<li class="text-muted">{m.projects_empty()}</li>
	{/each}
</ul>

{#if data.manager}
	{#if data.sites.length}
		<form method="POST" action="?/create" use:enhance class="card grid grid-cols-2 gap-3">
			<input type="hidden" name="key" value={k} />
			<h2 class="col-span-2 font-semibold">{m.project_new()}</h2>
			<label class="col-span-2">
				<span class="label">{m.title()}</span>
				<input class="input w-full" name="title" required maxlength="200" />
			</label>
			<label class="col-span-2">
				<span class="label">{m.site()}</span>
				<select class="input w-full" name="site_id" required>
					{#each data.sites as s (s.id)}<option value={s.id}>{s.address_text}</option>{/each}
				</select>
			</label>
			<label><span class="label">{m.starts_on()}</span><input class="input w-full" type="date" name="starts_on" /></label>
			<label><span class="label">{m.ends_on()}</span><input class="input w-full" type="date" name="ends_on" /></label>
			<div><button class="btn-primary">{m.create()}</button></div>
		</form>
	{:else}
		<p class="card">{m.projects_need_site()} <a class="text-primary" href="/w/{data.ws.id}/sites">{m.nav_sites()}</a></p>
	{/if}
	{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
{/if}
