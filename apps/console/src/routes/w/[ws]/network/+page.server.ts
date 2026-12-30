import { getLocale } from '#lib/paraglide/runtime.js';
import { address, failed, int, key, opt, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, parent }) => {
	const { manager } = await parent();
	const path = { path: { ws: params.ws } };
	const [network, tags, invites] = await Promise.all([
		locals.api.GET('/v1/w/{ws}/providers', { params: path }),
		locals.api.GET('/v1/trade-tags'),
		manager ? locals.api.GET('/v1/w/{ws}/invites', { params: path }) : Promise.resolve({ data: [] })
	]);
	return { network: network.data ?? [], tags: tags.data ?? [], invites: invites.data ?? [], key: crypto.randomUUID() };
};

export const actions: Actions = {
	invite: async ({ request, locals, params }) => {
		const f = await request.formData();
		const kind = text(f, 'kind') === 'member' ? 'member' : 'provider';
		const role = text(f, 'member_role') === 'viewer' ? 'viewer' : 'coordinator';
		const { error, response } = await locals.api.POST('/v1/w/{ws}/invites', {
			params: { path: { ws: params.ws }, header: { 'Idempotency-Key': key(f) } },
			body: {
				kind,
				...address(f, 'phone'),
				name: opt(f, 'name'),
				member_role: kind === 'member' ? role : undefined,
				locale: getLocale()
			}
		});
		if (error) return failed(response, error, { form: 'invite' });
		return { invited: true };
	},
	/**
	 * A fresh link of an open invitation for the coordinator to hand over
	 * (no SMS gateway, or the SMS did not arrive). It goes to the page once
	 * and is kept nowhere; the api audits it.
	 */
	link: async ({ request, locals, params }) => {
		const f = await request.formData();
		const invite = text(f, 'invite');
		const { data, error, response } = await locals.api.POST('/v1/w/{ws}/invites/{invite}/link', {
			params: { path: { ws: params.ws, invite }, header: { 'Idempotency-Key': key(f) } }
		});
		if (!data) return failed(response, error, { form: 'link' });
		return { link: { invite, url: data.link, expires_at: data.expires_at } };
	},
	tag: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error, response } = await locals.api.POST('/v1/trade-tags', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { workspace_id: params.ws, label: text(f, 'label') }
		});
		if (error) return failed(response, error, { form: 'tag' });
	},
	update: async ({ request, locals, params }) => {
		const f = await request.formData();
		const status = opt(f, 'status') as 'active' | 'archived' | undefined;
		const { error, response } = await locals.api.PATCH('/v1/w/{ws}/providers/{provider}', {
			params: { path: { ws: params.ws, provider: text(f, 'provider') }, header: { 'Idempotency-Key': key(f) } },
			body: {
				private_note: text(f, 'private_note'),
				private_rating: int(f, 'private_rating') ?? 0,
				trade_tags: f.getAll('trade_tags').map(String),
				status
			}
		});
		if (error) return failed(response, error, { form: text(f, 'provider') });
	}
};
