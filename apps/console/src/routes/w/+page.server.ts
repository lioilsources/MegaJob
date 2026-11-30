import { redirect } from '@sveltejs/kit';
import { failed, key, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals }) => ({
	workspaces: locals.me?.workspaces ?? [],
	key: crypto.randomUUID()
});

export const actions: Actions = {
	create: async ({ request, locals }) => {
		const f = await request.formData();
		const { data, error, response } = await locals.api.POST('/v1/workspaces', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { name: text(f, 'name') }
		});
		if (!data) return failed(response, error);
		redirect(303, `/w/${data.id}`);
	}
};
