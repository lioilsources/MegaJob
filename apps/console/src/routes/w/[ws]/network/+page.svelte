<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';
	import { inviteKindLabel } from '#lib/labels.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
	let kind = $state('provider');
	let copied = $state(false);

	const day = (iso: string) =>
		new Intl.DateTimeFormat('cs', { dateStyle: 'medium', timeZone: 'Europe/Prague' }).format(new Date(iso));
	const open = (i: { accepted_at?: string; expires_at: string }) => !i.accepted_at && new Date(i.expires_at) > new Date();
	const stateLabel = (i: { accepted_at?: string; expires_at: string }) =>
		i.accepted_at ? m.invite_state_accepted() : open(i) ? m.invite_state_open() : m.invite_state_expired();

	async function copy(url: string) {
		await navigator.clipboard.writeText(url);
		copied = true;
	}
</script>

<section class="mb-6 space-y-2">
	{#each data.network as e (e.provider_id)}
		<details class="card">
			<summary class="flex cursor-pointer items-center gap-3">
				<span class="flex-1 font-medium">{e.name || e.email || e.phone}</span>
				<span class="text-sm text-muted">{e.email || e.phone}</span>
				{#each e.trade_tags as t (t)}<span class="chip">{data.tags.find((x) => x.slug === t)?.label ?? t}</span>{/each}
				{#if e.private_rating}<span class="text-sm">★ {e.private_rating}</span>{/if}
				{#if e.status === 'archived'}<span class="chip">{m.archived()}</span>{/if}
			</summary>
			{#if data.manager}
				<form method="POST" action="?/update" use:enhance class="mt-3 space-y-2">
					<input type="hidden" name="key" value={k} />
					<input type="hidden" name="provider" value={e.provider_id} />
					<div class="flex flex-wrap gap-2">
						{#each data.tags as t (t.slug)}
							<label class="chip"><input type="checkbox" name="trade_tags" value={t.slug} checked={e.trade_tags.includes(t.slug)} /> {t.label}</label>
						{/each}
					</div>
					<label class="block"><span class="label">{m.private_note()}</span>
						<textarea class="input w-full" name="private_note" maxlength="4000">{e.private_note}</textarea></label>
					<label><span class="label">{m.private_rating()}</span>
						<select class="input" name="private_rating">
							<option value="0">–</option>
							{#each [1, 2, 3, 4, 5] as r (r)}<option value={r} selected={e.private_rating === r}>{r}</option>{/each}
						</select></label>
					<label><span class="label">{m.status()}</span>
						<select class="input" name="status">
							<option value="active" selected={e.status !== 'archived'}>{m.active()}</option>
							<option value="archived" selected={e.status === 'archived'}>{m.archived()}</option>
						</select></label>
					<button class="btn-primary">{m.save()}</button>
					{#if form?.form === e.provider_id && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
				</form>
			{/if}
		</details>
	{:else}
		<p class="text-muted">{m.network_empty()}</p>
	{/each}
</section>

{#if data.manager}
	<div class="grid gap-4 md:grid-cols-2">
		<form method="POST" action="?/invite" use:enhance class="card space-y-2">
			<input type="hidden" name="key" value={k} />
			<h2 class="font-semibold">{m.invite_sms()}</h2>
			<label class="block"><span class="label">{m.login_phone_or_email()}</span><input class="input w-full" name="phone" inputmode="email" autocapitalize="none" autocomplete="off" required /></label>
			<label class="block"><span class="label">{m.person_name()}</span><input class="input w-full" name="name" maxlength="100" autocomplete="off" /></label>
			<p class="text-xs text-muted">{m.invite_name_hint()}</p>
			<label><span class="label">{m.invite_kind()}</span>
				<select class="input" name="kind" bind:value={kind}>
					<option value="provider">{m.invite_kind_provider()}</option>
					<option value="member">{m.invite_kind_member()}</option>
				</select></label>
			{#if kind === 'member'}
				<select class="input" name="member_role">
					<option value="coordinator">{m.role_coordinator()}</option>
					<option value="viewer">{m.role_viewer()}</option>
				</select>
			{/if}
			<button class="btn-primary">{m.send()}</button>
			{#if form?.invited}<p class="text-ok text-sm">{m.invite_sent()}</p>{/if}
			{#if form?.form === 'invite' && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
		</form>
		<form method="POST" action="?/tag" use:enhance class="card space-y-2">
			<input type="hidden" name="key" value={k} />
			<h2 class="font-semibold">{m.trade_new()}</h2>
			<input class="input w-full" name="label" required maxlength="80" />
			<button class="btn">{m.create()}</button>
			{#if form?.form === 'tag' && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
		</form>
	</div>
	{#if data.invites.length}
		<h2 id="invites" class="mt-6 mb-2 font-semibold">{m.invites()}</h2>
		<ul class="space-y-1 text-sm">
			{#each data.invites as i (i.id)}
				<li data-testid="invite">
					<div class="flex items-center gap-2">
						<span class="flex-1">{#if i.name}{i.name} · {/if}{i.email || i.phone} · {inviteKindLabel(i.kind)} · {stateLabel(i)}</span>
						{#if open(i)}
							<form method="POST" action="?/link" use:enhance={() => { copied = false; }}>
								<input type="hidden" name="key" value={k} />
								<input type="hidden" name="invite" value={i.id} />
								<button class="btn text-xs">{m.invite_link()}</button>
							</form>
						{/if}
					</div>
					{#if form?.link?.invite === i.id}
						{@const link = form.link}
						<div class="card mt-1 space-y-2">
							<label class="block">
								<span class="label">{m.invite_link_for({ phone: i.email || i.phone })}</span>
								<input class="input w-full font-mono text-xs" readonly value={link.url} onfocus={(e) => e.currentTarget.select()} />
							</label>
							<button type="button" class="btn-primary text-xs" onclick={() => copy(link.url)}>
								{copied ? m.copied() : m.copy()}
							</button>
							<p class="text-xs text-muted">{m.invite_link_hint({ date: day(link.expires_at) })}</p>
						</div>
					{/if}
				</li>
			{/each}
		</ul>
		{#if form?.form === 'link' && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
	{/if}
{/if}
