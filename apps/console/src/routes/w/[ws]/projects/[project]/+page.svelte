<script lang="ts">
	import { enhance } from '$app/forms';
	import { m } from '#lib/paraglide/messages.js';
	import { errorText } from '#lib/errors.js';
	import { buildTree, flatten, moves } from '#lib/outline.js';
	import {
		CONTACT_ROLES,
		NODE_KINDS,
		NODE_STATUSES,
		PROJECT_STATUSES,
		SHIFT_KINDS,
		clock,
		contactRoleLabel,
		mediaKindLabel,
		nodeKindLabel,
		nodeStatusLabel,
		projectStatusLabel,
		shiftKindLabel,
		shiftStatusLabel
	} from '#lib/labels.js';

	let { data, form } = $props();
	const k = $derived(form?.key ?? data.key);
	const p = $derived(data.project);
	const tree = $derived(buildTree(data.nodes));
	const rows = $derived(flatten(tree));
	const crewName = (id?: string) => data.network.find((e) => e.provider_id === id)?.name ?? '';
	const err = (name: string) => (form?.form === name ? errorText(form?.code) : '');
	const entry = (shift: string) => data.diary.find((d) => d.shift_id === shift);
	const photos = (shift: string) => data.media.filter((x) => x.shift_id === shift);
	type Match = NonNullable<(typeof data.media)[number]['match']>;
	const matchText = (x: Match) =>
		x.same_workspace
			? (x.kind === 'exact' ? m.media_same_here : m.media_similar_here)({ project: x.project_title ?? '' })
			: x.kind === 'exact'
				? m.media_same_elsewhere()
				: m.media_similar_elsewhere();
	const arrows = { up: '↑', down: '↓', indent: '→', outdent: '←' } as const;
</script>

<a href="/w/{data.ws.id}" class="text-sm text-muted">← {m.nav_projects()}</a>
<header class="my-3 flex items-center gap-3">
	<h2 class="text-2xl font-semibold">{p.title}</h2>
	<span class="chip">{projectStatusLabel(p.status)}</span>
	<span class="text-muted">{p.address_text}</span>
	<a class="btn text-sm" href="/w/{data.ws.id}/projects/{p.id}/export.pdf" download data-sveltekit-reload>{m.export_pdf()}</a>
</header>

{#if data.manager}
	<form method="POST" action="?/update" use:enhance class="card mb-6 flex flex-wrap items-end gap-3">
		<input type="hidden" name="key" value={k} />
		<label><span class="label">{m.title()}</span><input class="input" name="title" value={p.title} /></label>
		<label><span class="label">{m.status()}</span>
			<select class="input" name="status">
				{#each PROJECT_STATUSES as s (s)}<option value={s} selected={s === p.status}>{projectStatusLabel(s)}</option>{/each}
			</select></label>
		<label><span class="label">{m.starts_on()}</span><input class="input" type="date" name="starts_on" value={p.starts_on ?? ''} /></label>
		<label><span class="label">{m.ends_on()}</span><input class="input" type="date" name="ends_on" value={p.ends_on ?? ''} /></label>
		<button class="btn-primary">{m.save()}</button>
		{#if err('project')}<p class="error w-full">{err('project')}</p>{/if}
	</form>
{/if}

<div class="grid gap-6 lg:grid-cols-3">
	<section class="space-y-3 lg:col-span-2">
		<h3 class="text-lg font-semibold">{m.outline()}</h3>
		<ul class="card space-y-1">
			{#each rows as n (n.id)}
				{@const mv = moves(tree, n.id)}
				<li style="padding-left: {n.depth * 1.5}rem">
					<details>
						<summary class="flex cursor-pointer items-center gap-2">
							<span class="chip">{nodeKindLabel(n.kind)}</span>
							<span class="flex-1">{n.title}</span>
							{#if n.delegated_provider_id}<span class="chip">{m.delegated_to({ crew: crewName(n.delegated_provider_id) })}</span>{/if}
							{#if n.planned_start}<span class="text-xs text-muted">{n.planned_start} – {n.planned_end ?? ''}</span>{/if}
							<span class="text-xs">{nodeStatusLabel(n.status)}</span>
						</summary>
						{#if data.manager}
							<div class="my-2 space-y-2 rounded-lg bg-fill p-2">
								<div class="flex gap-1">
									{#each Object.entries(mv) as [dir, to] (dir)}
										<form method="POST" action="?/nodeMove" use:enhance>
											<input type="hidden" name="key" value={k} />
											<input type="hidden" name="node" value={n.id} />
											<input type="hidden" name="parent_id" value={to?.parent_id ?? ''} />
											<input type="hidden" name="position" value={to?.position} />
											<button class="btn" title={dir}>{arrows[dir as keyof typeof arrows]}</button>
										</form>
									{/each}
									<form method="POST" action="?/nodeDelete" use:enhance>
										<input type="hidden" name="key" value={k} />
										<input type="hidden" name="node" value={n.id} />
										<button class="btn text-warn">{m.delete()}</button>
									</form>
								</div>
								<form method="POST" action="?/nodeUpdate" use:enhance class="flex flex-wrap items-end gap-2">
									<input type="hidden" name="key" value={k} />
									<input type="hidden" name="node" value={n.id} />
									<input class="input" name="title" value={n.title} />
									<select class="input" name="kind">
										{#each NODE_KINDS as x (x)}<option value={x} selected={x === n.kind}>{nodeKindLabel(x)}</option>{/each}
									</select>
									<select class="input" name="status">
										{#each NODE_STATUSES as x (x)}<option value={x} selected={x === n.status}>{nodeStatusLabel(x)}</option>{/each}
									</select>
									<input class="input" type="date" name="planned_start" value={n.planned_start ?? ''} />
									<input class="input" type="date" name="planned_end" value={n.planned_end ?? ''} />
									<label><span class="label">{m.delegate()}</span>
										<select class="input" name="delegate">
											<option value="">–</option>
											{#each data.network as e (e.provider_id)}
												<option value={e.provider_id} selected={e.provider_id === n.delegated_provider_id}>{e.name || e.email || e.phone}</option>
											{/each}
										</select></label>
									<button class="btn-primary">{m.save()}</button>
								</form>
								<form method="POST" action="?/nodeCreate" use:enhance class="flex flex-wrap gap-2">
									<input type="hidden" name="key" value={k} />
									<input type="hidden" name="parent_id" value={n.parent_id ?? ''} />
									<input type="hidden" name="position" value={n.position + 1} />
									<select class="input" name="kind">
										{#each NODE_KINDS as x (x)}<option value={x}>{nodeKindLabel(x)}</option>{/each}
									</select>
									<input class="input flex-1" name="title" required placeholder={m.insert_after()} />
									<button class="btn">{m.insert()}</button>
								</form>
								<form method="POST" action="?/nodeCreate" use:enhance class="flex flex-wrap gap-2">
									<input type="hidden" name="key" value={k} />
									<input type="hidden" name="parent_id" value={n.id} />
									<select class="input" name="kind">
										{#each NODE_KINDS as x (x)}<option value={x} selected={x === 'package'}>{nodeKindLabel(x)}</option>{/each}
									</select>
									<input class="input flex-1" name="title" required placeholder={m.add_child()} />
									<button class="btn">{m.insert()}</button>
								</form>
							</div>
						{/if}
					</details>
				</li>
			{:else}
				<li class="text-muted">{m.outline_empty()}</li>
			{/each}
		</ul>
		{#if data.manager}
			<form method="POST" action="?/nodeCreate" use:enhance class="flex gap-2">
				<input type="hidden" name="key" value={k} />
				<select class="input" name="kind">
					{#each NODE_KINDS as x (x)}<option value={x}>{nodeKindLabel(x)}</option>{/each}
				</select>
				<input class="input flex-1" name="title" required placeholder={m.layer_new()} />
				<button class="btn-primary">{m.insert()}</button>
			</form>
		{/if}
		{#if err('outline')}<p class="error">{err('outline')}</p>{/if}

		<h3 class="pt-4 text-lg font-semibold">{m.shifts()}</h3>
		<ul class="space-y-2">
			{#each data.shifts as s (s.id)}
				<li class="card space-y-2">
					<div class="flex flex-wrap items-center gap-3">
						<span class="font-medium">{s.planned_date} {s.window_start}–{s.window_end}</span>
						<span>{s.member_name}</span>
						{#if s.node_title}<span class="chip">{s.node_title}</span>{/if}
						<span class="text-xs text-muted">{shiftKindLabel(s.kind)}</span>
						<span class="flex-1"></span>
						<span class="chip {s.status === 'firm' ? 'text-ok' : s.status === 'declined' || s.status === 'released' ? 'text-warn' : ''}">{shiftStatusLabel(s.status)}</span>
					</div>
					{#if s.task_summary}<p class="text-sm">{s.task_summary}</p>{/if}
					{#if s.check_in_at}
						<p class="text-sm {s.check_in_verified ? 'text-ok' : 'text-warn'}" data-testid="presence">
							{s.check_in_verified ? m.presence_in({ time: clock(s.check_in_at) }) : m.presence_unverified({ time: clock(s.check_in_at) })}
							{#if s.check_out_at}· {m.presence_out({ time: clock(s.check_out_at) })}{/if}
						</p>
					{/if}
					{#if entry(s.id)}
						{@const d = entry(s.id)!}
						<div class="space-y-1 text-sm" data-testid="diary">
							<p class="flex flex-wrap gap-2">
								<span class="font-medium">{m.diary()}</span>
								{#if d.percent_done != null}<span>{m.diary_percent({ percent: d.percent_done })}</span>{/if}
								<span class="chip {d.closed_at ? 'text-ok' : 'text-muted'}">{d.closed_at ? m.diary_closed() : m.diary_open()}</span>
								<span class="text-muted">{m.diary_photos({ before: d.photos_before, after: d.photos_after })}</span>
							</p>
							{#if d.note}<p>{d.note}</p>{/if}
							{#if d.material}<p class="text-muted">{m.diary_material({ material: d.material })}</p>{/if}
							{#if d.tasks_done.length}<p class="text-muted">{m.diary_tasks({ tasks: d.tasks_done.join(', ') })}</p>{/if}
							{#each d.voice_notes as v (v.id)}
								<div class="flex flex-wrap items-center gap-2" data-testid="voice">
									<span class="text-xs text-muted">{clock(v.captured_at)}</span>
									<audio controls preload="none" src="/w/{data.ws.id}/voice/{v.id}"></audio>
									<span class={v.transcript_status === 'done' ? '' : 'text-muted'}>
										{v.transcript_status === 'done' ? v.transcript : v.transcript_status === 'failed' ? m.transcript_failed() : m.transcript_pending()}
									</span>
								</div>
							{/each}
						</div>
					{/if}
					{#if photos(s.id).length}
						<ul class="flex flex-wrap gap-2" aria-label={m.photos()}>
							{#each photos(s.id) as x (x.id)}
								<li class="w-28 space-y-1 text-xs" data-testid="photo">
									<a href="/w/{data.ws.id}/media/{x.id}" target="_blank" rel="noopener">
										<img class="h-20 w-28 rounded object-cover" src="/w/{data.ws.id}/media/{x.id}" alt={mediaKindLabel(x.kind)} loading="lazy" />
									</a>
									<span>{mediaKindLabel(x.kind)} {clock(x.captured_at)}</span>
									{#if x.match}<p class="text-warn" data-testid="photo-match">{matchText(x.match)}</p>{/if}
								</li>
							{/each}
						</ul>
					{/if}
					{#if data.manager && s.status !== 'cancelled'}
						<details>
							<summary class="cursor-pointer text-sm text-muted">{m.shift_change()}</summary>
							<a class="text-sm underline" href="/w/{data.ws.id}/audit?entity_id={s.id}">{m.audit_history()}</a>
							{#if ['offered', 'declined', 'released'].includes(s.status)}
								<form method="POST" action="?/shiftUpdate" use:enhance class="mt-2 flex flex-wrap gap-2">
									<input type="hidden" name="key" value={k} />
									<input type="hidden" name="shift" value={s.id} />
									<input class="input" type="date" name="planned_date" value={s.planned_date} />
									<input class="input" type="time" name="window_start" value={s.window_start} />
									<input class="input" type="time" name="window_end" value={s.window_end} />
									<select class="input" name="provider_id">
										{#each data.network as e (e.provider_id)}
											<option value={e.provider_id} selected={e.provider_id === s.provider_id}>{e.name || e.email || e.phone}</option>
										{/each}
									</select>
									<button class="btn">{s.status === 'offered' ? m.save() : m.shift_reoffer()}</button>
								</form>
							{/if}
							<form method="POST" action="?/shiftUpdate" use:enhance class="mt-2 flex gap-2">
								<input type="hidden" name="key" value={k} />
								<input type="hidden" name="shift" value={s.id} />
								<input type="hidden" name="cancel" value="1" />
								<input class="input flex-1" name="reason" required maxlength="500" placeholder={m.cancel_reason()} />
								<button class="btn text-warn">{m.shift_cancel()}</button>
							</form>
							{#if form?.shift === s.id && form?.code}<p class="error">{errorText(form.code)}</p>{/if}
						</details>
					{/if}
				</li>
			{:else}
				<li class="text-muted">{m.shifts_empty()}</li>
			{/each}
		</ul>
		{#if data.manager}
			{#if data.network.length}
				<form method="POST" action="?/shiftCreate" use:enhance class="card grid grid-cols-2 gap-2">
					<input type="hidden" name="key" value={k} />
					<h4 class="col-span-2 font-semibold">{m.shift_new()}</h4>
					<select class="input" name="provider_id" required>
						{#each data.network as e (e.provider_id)}<option value={e.provider_id}>{e.name || e.email || e.phone}</option>{/each}
					</select>
					<select class="input" name="node_id">
						<option value="">{m.shift_no_node()}</option>
						{#each rows as n (n.id)}<option value={n.id}>{'· '.repeat(n.depth)}{n.title}</option>{/each}
					</select>
					<input class="input" type="date" name="planned_date" required />
					<select class="input" name="kind">
						{#each SHIFT_KINDS as x (x)}<option value={x} selected={x === 'day'}>{shiftKindLabel(x)}</option>{/each}
					</select>
					<input class="input" type="time" name="window_start" value="07:30" required />
					<input class="input" type="time" name="window_end" value="15:30" required />
					<input class="input col-span-2" name="task_summary" maxlength="500" placeholder={m.task_summary()} />
					<textarea class="input col-span-2" name="tasks" rows="3" placeholder={m.tasks_hint()}></textarea>
					<div><button class="btn-primary">{m.shift_offer()}</button></div>
				</form>
			{:else}
				<p class="text-sm text-muted">{m.shifts_need_network()}</p>
			{/if}
			{#if err('shifts') && !form?.shift}<p class="error">{err('shifts')}</p>{/if}
		{/if}
	</section>

	<aside class="space-y-3">
		{#if data.manager}
			<h3 class="text-lg font-semibold">{m.contacts()}</h3>
			<ul class="card space-y-2">
				{#each data.contacts as c (c.user_id)}
					<li class="flex items-center gap-2">
						<span class="flex-1">{c.name || c.email || c.phone}<br /><span class="text-xs text-muted">{contactRoleLabel(c.role)} · {c.email || c.phone}</span></span>
						<form method="POST" action="?/removeContact" use:enhance>
							<input type="hidden" name="key" value={k} />
							<input type="hidden" name="user" value={c.user_id} />
							<button class="btn text-xs">{m.remove()}</button>
						</form>
					</li>
				{:else}
					<li class="text-sm text-muted">{m.contacts_empty()}</li>
				{/each}
			</ul>
			<form method="POST" action="?/invite" use:enhance class="card space-y-2">
				<input type="hidden" name="key" value={k} />
				<h4 class="font-semibold">{m.contact_invite()}</h4>
				<input class="input w-full" name="phone" inputmode="email" autocapitalize="none" autocomplete="off" required placeholder={m.login_phone_or_email()} />
				<input class="input w-full" name="name" maxlength="100" autocomplete="off" placeholder={m.person_name()} />
				<p class="text-xs text-muted">{m.invite_name_hint()}</p>
				<select class="input w-full" name="role">
					{#each CONTACT_ROLES as r (r)}<option value={r}>{contactRoleLabel(r)}</option>{/each}
				</select>
				<p class="text-xs text-muted">{m.contact_roles_hint()}</p>
				<button class="btn-primary">{m.send()}</button>
				{#if form?.invited}
					<p class="text-ok text-sm">{m.invite_sent()} <a class="underline" href="/w/{data.ws.id}/network#invites">{m.invites()}</a></p>
				{/if}
				{#if err('contacts')}<p class="error">{err('contacts')}</p>{/if}
			</form>
		{/if}
	</aside>
</div>
