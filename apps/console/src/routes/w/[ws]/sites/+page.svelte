<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
</script>

<section class="mb-6 space-y-2">
	{#each data.sites as s (s.id)}
		<details class="card">
			<summary class="flex cursor-pointer gap-3">
				<span class="flex-1 font-medium">{s.address_text}</span>
				<span class="text-sm text-muted">{m.geofence({ m: s.geofence_radius_m })}</span>
			</summary>
			{#if data.manager}
				<form method="POST" action="?/update" use:enhance class="mt-3 grid gap-2">
					<input type="hidden" name="key" value={k} />
					<input type="hidden" name="site" value={s.id} />
					<label><span class="label">{m.geofence_radius()}</span>
						<input class="input" type="number" min="30" max="2000" name="geofence_radius_m" value={s.geofence_radius_m} /></label>
					<label><span class="label">{m.access_note()}</span>
						<textarea class="input w-full" name="access_note" maxlength="2000">{s.access_note}</textarea></label>
					<label><span class="label">{m.building_note()}</span>
						<textarea class="input w-full" name="building_note" maxlength="2000">{s.building_note}</textarea></label>
					<div><button class="btn-primary">{m.save()}</button></div>
					{#if form?.form === s.id && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
				</form>
			{/if}
		</details>
	{:else}
		<p class="text-muted">{m.sites_empty()}</p>
	{/each}
</section>

{#if data.manager}
	<div class="card space-y-3">
		<h2 class="font-semibold">{m.site_new()}</h2>
		<form method="GET" class="flex gap-2">
			<input class="input flex-1" name="q" value={data.q} placeholder={m.address_search()} />
			<button class="btn">{m.search()}</button>
		</form>
		{#each data.addresses as a (a.ruian_id)}
			<form method="POST" action="?/create" use:enhance class="flex items-center gap-2">
				<input type="hidden" name="key" value={k} />
				<input type="hidden" name="ruian_id" value={a.ruian_id} />
				<span class="flex-1 text-sm">{a.label}</span>
				<button class="btn">{m.site_add()}</button>
			</form>
		{/each}
		<details>
			<summary class="cursor-pointer text-sm text-muted">{m.site_by_point()}</summary>
			<form method="POST" action="?/create" use:enhance class="mt-2 grid grid-cols-2 gap-2">
				<input type="hidden" name="key" value={k} />
				<input class="input col-span-2" name="address_text" required placeholder={m.address()} />
				<input class="input" name="lat" required placeholder="50.08" />
				<input class="input" name="lon" required placeholder="14.42" />
				<div><button class="btn">{m.site_add()}</button></div>
			</form>
		</details>
		{#if form?.created}<p class="text-ok text-sm">{m.saved()}</p>{/if}
		{#if form?.form === 'create' && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
	</div>
{/if}
