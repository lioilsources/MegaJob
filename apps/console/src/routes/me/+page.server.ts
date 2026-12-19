import { redirect } from '@sveltejs/kit';
import { failed, key, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

/** The signed-in person's own name, as everybody else sees it. */
export const load: PageServerLoad = ({ locals }) => {
	if (!locals.me) redirect(303, '/login?next=/me');
	return { key: crypto.randomUUID() };
};

export const actions: Actions = {
	default: async ({ request, locals }) => {
		const f = await request.formData();
		const { error, response } = await locals.api.PATCH('/v1/me', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { name: text(f, 'name') }
		});
		if (error) return failed(response, error);
		// A saved form is a finished write: the next one gets a new key.
		return { saved: true, key: crypto.randomUUID() };
	}
};
