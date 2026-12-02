<script lang="ts">
	import { m } from '#lib/paraglide/messages.js';
	import { auditActionLabel } from '#lib/labels.js';

	let { data } = $props();
	const when = (iso: string) =>
		new Intl.DateTimeFormat('cs', { dateStyle: 'short', timeStyle: 'short', timeZone: 'Europe/Prague' }).format(new Date(iso));
	const older = $derived(data.events.length ? data.events[data.events.length - 1].occurred_at : '');
</script>

<h2 class="mb-3 text-2xl font-semibold">{m.nav_audit()}</h2>
<ul class="space-y-1">
	{#each data.events as e (e.id)}
		<li class="card text-sm" data-testid="audit">
			<span class="text-muted">{when(e.occurred_at)}</span>
			<span class="font-medium">{auditActionLabel(e.action)}</span>
			<span>· {e.actor_name ?? m.audit_system()}</span>
			{#if typeof e.diff.reason === 'string' && e.diff.reason}<p>{m.audit_reason({ reason: e.diff.reason })}</p>{/if}
			<p class="font-mono text-xs text-muted">{JSON.stringify(e.diff)}</p>
		</li>
	{:else}
		<li class="text-muted">{m.audit_empty()}</li>
	{/each}
</ul>
{#if data.events.length === 200}
	<a class="btn mt-3" href="?{new URLSearchParams({ ...(data.entity_id ? { entity_id: data.entity_id } : {}), before: older })}"
		>{m.audit_more()}</a
	>
{/if}
