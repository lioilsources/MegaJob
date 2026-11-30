import { error, redirect } from '@sveltejs/kit';
import { failed, key } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

/** The SMS link of an invitation (B5): what it is for, then accept. */
export const load: PageServerLoad = async ({ locals, params }) => {
	const { data } = await locals.api.GET('/v1/invites/{token}', { params: { path: { token: params.token } } });
	if (!data) error(404);
	return { invite: data, key: crypto.randomUUID() };
};

export const actions: Actions = {
	default: async ({ request, locals, params, url }) => {
		if (!locals.me) redirect(303, `/login?next=${encodeURIComponent(url.pathname)}`);
		const f = await request.formData();
		const { data, error: err, response } = await locals.api.POST('/v1/invites/{token}/accept', {
			params: { path: { token: params.token }, header: { 'Idempotency-Key': key(f) } }
		});
		if (!data) return failed(response, err);
		if (data.kind === 'customer' && data.project_id) redirect(303, `/projects/${data.project_id}`);
		if (data.kind === 'member') redirect(303, `/w/${data.workspace_id}`);
		return { accepted: true };
	}
};
