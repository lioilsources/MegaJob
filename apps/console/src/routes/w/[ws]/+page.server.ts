import { redirect } from '@sveltejs/kit';
import { failed, key, opt, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	const path = { path: { ws: params.ws } };
	const [projects, sites] = await Promise.all([
		locals.api.GET('/v1/w/{ws}/projects', { params: path }),
		locals.api.GET('/v1/w/{ws}/sites', { params: path })
	]);
	return { projects: projects.data ?? [], sites: sites.data ?? [], key: crypto.randomUUID() };
};

export const actions: Actions = {
	create: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { data, error, response } = await locals.api.POST('/v1/w/{ws}/projects', {
			params: { path: { ws: params.ws }, header: { 'Idempotency-Key': key(f) } },
			body: { site_id: text(f, 'site_id'), title: text(f, 'title'), starts_on: opt(f, 'starts_on'), ends_on: opt(f, 'ends_on') }
		});
		if (!data) return failed(response, error);
		redirect(303, `/w/${params.ws}/projects/${data.id}`);
	}
};
