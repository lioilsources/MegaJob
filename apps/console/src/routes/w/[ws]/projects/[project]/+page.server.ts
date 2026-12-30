import { error } from '@sveltejs/kit';
import { getLocale } from '#lib/paraglide/runtime.js';
import { address, failed, int, key, opt, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

type NodeKind = 'layer' | 'package' | 'inspection' | 'delivery' | 'service' | 'approval' | 'gate' | 'wait';
type NodeStatus = 'planned' | 'ready' | 'in_progress' | 'done' | 'cancelled';
type ProjectStatus = 'planned' | 'active' | 'done' | 'cancelled';
type ShiftKind = 'micro' | 'half' | 'day' | 'block_day';
type ContactRole = 'manager' | 'resident' | 'trusted';

export const load: PageServerLoad = async ({ locals, params, parent }) => {
	const { manager } = await parent();
	const path = { path: { ws: params.ws, project: params.project } };
	const project = await locals.api.GET('/v1/w/{ws}/projects/{project}', { params: path });
	if (!project.data) error(404);
	const none = Promise.resolve({ data: [] });
	const [nodes, shifts, media, diary, contacts, network] = await Promise.all([
		locals.api.GET('/v1/w/{ws}/projects/{project}/nodes', { params: path }),
		locals.api.GET('/v1/w/{ws}/projects/{project}/shifts', { params: path }),
		locals.api.GET('/v1/w/{ws}/projects/{project}/media', { params: path }),
		locals.api.GET('/v1/w/{ws}/projects/{project}/diary', { params: path }),
		manager ? locals.api.GET('/v1/w/{ws}/projects/{project}/contacts', { params: path }) : none,
		manager ? locals.api.GET('/v1/w/{ws}/providers', { params: { path: { ws: params.ws } } }) : none
	]);
	return {
		project: project.data,
		nodes: nodes.data ?? [],
		shifts: shifts.data ?? [],
		media: media.data ?? [],
		diary: diary.data ?? [],
		contacts: contacts.data ?? [],
		network: (network.data ?? []).filter((e) => e.status === 'active'),
		key: crypto.randomUUID()
	};
};

const header = (f: FormData) => ({ 'Idempotency-Key': key(f) });

export const actions: Actions = {
	update: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.PATCH('/v1/w/{ws}/projects/{project}', {
			params: { path: { ws: params.ws, project: params.project }, header: header(f) },
			body: {
				title: opt(f, 'title'),
				status: opt(f, 'status') as ProjectStatus | undefined,
				starts_on: opt(f, 'starts_on'),
				ends_on: opt(f, 'ends_on')
			}
		});
		if (err) return failed(response, err, { form: 'project' });
	},
	invite: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.POST('/v1/w/{ws}/projects/{project}/contacts', {
			params: { path: { ws: params.ws, project: params.project }, header: header(f) },
			body: { ...address(f, 'phone'), name: opt(f, 'name'), role: text(f, 'role') as ContactRole, locale: getLocale() }
		});
		if (err) return failed(response, err, { form: 'contacts' });
		return { invited: true };
	},
	removeContact: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.DELETE('/v1/w/{ws}/projects/{project}/contacts/{user}', {
			params: { path: { ws: params.ws, project: params.project, user: text(f, 'user') }, header: header(f) }
		});
		if (err) return failed(response, err, { form: 'contacts' });
	},
	nodeCreate: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.POST('/v1/w/{ws}/projects/{project}/nodes', {
			params: { path: { ws: params.ws, project: params.project }, header: header(f) },
			body: {
				parent_id: opt(f, 'parent_id'),
				kind: text(f, 'kind') as NodeKind,
				title: text(f, 'title'),
				position: int(f, 'position')
			}
		});
		if (err) return failed(response, err, { form: 'outline' });
	},
	nodeUpdate: async ({ request, locals, params }) => {
		const f = await request.formData();
		const delegate = text(f, 'delegate');
		const { error: err, response } = await locals.api.PATCH('/v1/w/{ws}/projects/{project}/nodes/{node}', {
			params: { path: { ws: params.ws, project: params.project, node: text(f, 'node') }, header: header(f) },
			body: {
				title: opt(f, 'title'),
				kind: opt(f, 'kind') as NodeKind | undefined,
				status: opt(f, 'status') as NodeStatus | undefined,
				planned_start: opt(f, 'planned_start'),
				planned_end: opt(f, 'planned_end'),
				...(f.has('delegate') ? (delegate ? { delegated_provider_id: delegate } : { clear_delegation: true }) : {})
			}
		});
		if (err) return failed(response, err, { form: 'outline' });
	},
	nodeMove: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.POST('/v1/w/{ws}/projects/{project}/nodes/{node}/move', {
			params: { path: { ws: params.ws, project: params.project, node: text(f, 'node') }, header: header(f) },
			body: { parent_id: opt(f, 'parent_id'), position: int(f, 'position') ?? 0 }
		});
		if (err) return failed(response, err, { form: 'outline' });
	},
	nodeDelete: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.DELETE('/v1/w/{ws}/projects/{project}/nodes/{node}', {
			params: { path: { ws: params.ws, project: params.project, node: text(f, 'node') }, header: header(f) }
		});
		if (err) return failed(response, err, { form: 'outline' });
	},
	shiftCreate: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error: err, response } = await locals.api.POST('/v1/w/{ws}/projects/{project}/shifts', {
			params: { path: { ws: params.ws, project: params.project }, header: header(f) },
			body: {
				provider_id: text(f, 'provider_id'),
				node_id: opt(f, 'node_id'),
				planned_date: text(f, 'planned_date'),
				window_start: text(f, 'window_start'),
				window_end: text(f, 'window_end'),
				kind: text(f, 'kind') as ShiftKind,
				task_summary: opt(f, 'task_summary'),
				tasks: text(f, 'tasks')
					.split('\n')
					.map((t) => t.trim())
					.filter(Boolean)
			}
		});
		if (err) return failed(response, err, { form: 'shifts' });
	},
	shiftUpdate: async ({ request, locals, params }) => {
		const f = await request.formData();
		const cancel = text(f, 'cancel') === '1';
		const { error: err, response } = await locals.api.PATCH('/v1/w/{ws}/projects/{project}/shifts/{shift}', {
			params: { path: { ws: params.ws, project: params.project, shift: text(f, 'shift') }, header: header(f) },
			body: cancel
				? { cancel: true, reason: text(f, 'reason') }
				: {
						planned_date: opt(f, 'planned_date'),
						window_start: opt(f, 'window_start'),
						window_end: opt(f, 'window_end'),
						provider_id: opt(f, 'provider_id')
					}
		});
		if (err) return failed(response, err, { form: 'shifts', shift: text(f, 'shift') });
	}
};
