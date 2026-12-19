<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
	const verifyKey = crypto.randomUUID();
</script>

<div class="card mx-auto max-w-sm space-y-4">
	<h1 class="text-xl font-semibold">{m.login_title()}</h1>
	{#if !form?.sent}
		<form method="POST" action="?/request" use:enhance class="space-y-3">
			<input type="hidden" name="key" value={k} />
			<label class="block">
				<span class="label">{m.login_phone_or_email()}</span>
				<input class="input w-full" name="phone" inputmode="email" autocomplete="username" autocapitalize="none" required value={form?.phone ?? ''} />
			</label>
			<button class="btn-primary">{m.login_send_code()}</button>
		</form>
	{:else}
		<p class="text-sm">{m.login_code_sent({ phone: String(form.phone ?? '') })}</p>
		{#if String(form.phone ?? '').includes('@')}<p class="text-xs text-muted">{m.login_code_hint()}</p>{/if}
		<form method="POST" action="?/verify" use:enhance class="space-y-3">
			<input type="hidden" name="key" value={form?.code ? form.key : verifyKey} />
			<input type="hidden" name="phone" value={form.phone} />
			<label class="block">
				<span class="label">{m.login_code()}</span>
				<input class="input w-full" name="code" inputmode="numeric" autocomplete="one-time-code" required />
			</label>
			<button class="btn-primary">{m.login_submit()}</button>
		</form>
	{/if}
	{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
</div>
