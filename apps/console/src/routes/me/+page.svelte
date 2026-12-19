<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
</script>

<form method="POST" use:enhance={() => ({ update }) => update({ reset: false })} class="card mx-auto max-w-md space-y-3">
	<input type="hidden" name="key" value={k} />
	<h1 class="text-xl font-semibold">{m.nav_profile()}</h1>
	<p class="text-sm text-muted">{[data.me?.email, data.me?.phone].filter(Boolean).join(' · ')}</p>
	<label class="block"><span class="label">{m.profile_name()}</span>
		<input class="input w-full" name="name" required maxlength="100" autocomplete="name" value={data.me?.name ?? ''} /></label>
	<p class="text-xs text-muted">{m.profile_name_hint()}</p>
	<button class="btn-primary">{m.save()}</button>
	{#if form?.saved}<p class="text-ok text-sm">{m.saved()}</p>{/if}
	{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
</form>
