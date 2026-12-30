<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
	const inv = $derived(data.invite);
</script>

<div class="card mx-auto max-w-md space-y-3">
	<h1 class="text-xl font-semibold">{m.invite_title({ workspace: inv.workspace_name })}</h1>
	{#if inv.project_title}<p>{m.invite_project({ project: inv.project_title })}</p>{/if}
	<p class="text-sm text-muted">{m.invite_for_phone({ phone: inv.email_hint || inv.phone_hint })}</p>
	{#if form?.accepted}
		<p class="text-ok">{m.invite_accepted_provider()}</p>
	{:else if inv.status === 'expired'}
		<p class="error">{m.err_invite_expired()}</p>
	{:else if inv.status === 'accepted' && !data.me}
		<p class="error">{m.err_invite_used()}</p>
	{:else}
		<form method="POST" use:enhance>
			<input type="hidden" name="key" value={k} />
			<button class="btn-primary">{data.me ? m.invite_accept() : m.invite_sign_in()}</button>
		</form>
	{/if}
	{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
</div>
