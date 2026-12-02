<script lang="ts">
	import { enhance } from '$app/forms';
	import { invalidate } from '$app/navigation';
	import { m } from '#lib/paraglide/messages.js';
	import { clock, shiftStatusLabel } from '#lib/labels.js';
	import { errorText } from '#lib/errors.js';

	let { data, form } = $props();
	const b = $derived(data.board);

	// A10: the board follows the day without reloading the page.
	$effect(() => {
		const timer = setInterval(() => invalidate('app:board'), 15_000);
		return () => clearInterval(timer);
	});

	type Alert = (typeof data.board.alerts)[number];
	const alertText = (a: Alert) => {
		const member = String(a.payload.member ?? '');
		switch (a.type) {
			case 'shift_late':
				return m.alert_shift_late({ member, time: String(a.payload.window_start ?? '') });
			case 'presence_unverified':
				return m.alert_presence_unverified({ member });
			case 'media_match':
				return m.alert_media_match({ member });
			case 'shift_released':
				return m.alert_shift_released({ member });
			case 'shift_declined':
				return m.alert_shift_declined({ member });
			default:
				return m.alert_other({ member, type: a.type });
		}
	};
</script>

<div class="flex items-center gap-3">
	<h2 class="text-2xl font-semibold">{m.nav_board()}</h2>
	<form method="GET" class="flex gap-2">
		<input class="input" type="date" name="day" value={b.day} onchange={(e) => e.currentTarget.form?.requestSubmit()} />
	</form>
	<span class="text-xs text-muted">{m.board_refresh()}</span>
</div>

{#if b.alerts.length}
	<section class="card my-3 space-y-1" data-testid="alerts">
		<div class="flex items-center gap-3">
			<h3 class="font-semibold">{m.board_alerts()}</h3>
			<span class="flex-1"></span>
			<form method="POST" action="?/read" use:enhance>
				<input type="hidden" name="key" value={form?.key ?? data.key} />
				<input type="hidden" name="up_to" value={b.alerts[0].created_at} />
				<button class="btn text-sm">{m.board_read()}</button>
			</form>
		</div>
		{#each b.alerts as a (a.id)}
			<p class="text-sm {a.type === 'shift_late' || a.type === 'presence_unverified' ? 'text-warn' : ''}">
				<span class="text-muted">{clock(a.created_at)}</span>
				{alertText(a)}
			</p>
		{/each}
		{#if form?.code}<p class="error">{errorText(form.code)}</p>{/if}
	</section>
{/if}

<ul class="my-3 space-y-2">
	{#each b.shifts as s (s.id)}
		<li class="card flex flex-wrap items-center gap-3 {s.late ? 'border-warn' : ''}" data-testid="board-shift">
			<span class="font-medium">{s.window_start}–{s.window_end}</span>
			<a class="underline" href="/w/{data.ws.id}/projects/{s.project_id}">{s.project_title}</a>
			<span>{s.member_name}</span>
			{#if s.node_title}<span class="chip">{s.node_title}</span>{/if}
			<span class="flex-1"></span>
			{#if s.late}
				<span class="chip text-warn" data-testid="late">{m.board_late()}</span>
			{:else if s.check_out_at}
				<span class="text-sm">{m.board_out({ from: clock(s.check_in_at), to: clock(s.check_out_at) })}</span>
			{:else if s.check_in_at}
				<span class="text-sm {s.check_in_verified ? 'text-ok' : 'text-warn'}">{m.board_in({ time: clock(s.check_in_at) })}</span>
			{/if}
			{#if s.percent_done != null}<span class="text-sm">{m.diary_percent({ percent: s.percent_done })}</span>{/if}
			<span class="text-xs text-muted">{m.diary_photos({ before: s.photos_before, after: s.photos_after })}</span>
			<span class="chip">{shiftStatusLabel(s.status)}</span>
		</li>
	{:else}
		<li class="text-muted">{m.board_empty()}</li>
	{/each}
</ul>
