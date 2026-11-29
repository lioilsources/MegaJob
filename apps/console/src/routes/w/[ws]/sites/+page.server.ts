import { failed, int, key, opt, text } from '#lib/server/forms.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params, url }) => {
	const q = url.searchParams.get('q')?.trim() ?? '';
	const [sites, addresses] = await Promise.all([
		locals.api.GET('/v1/w/{ws}/sites', { params: { path: { ws: params.ws } } }),
		q.length >= 3 ? locals.api.GET('/v1/addresses', { params: { query: { q } } }) : Promise.resolve({ data: [] })
	]);
	return { sites: sites.data ?? [], addresses: addresses.data ?? [], q, key: crypto.randomUUID() };
};

const num = (f: FormData, name: string) => {
	const v = Number(text(f, name).replace(',', '.'));
	return text(f, name) === '' || !Number.isFinite(v) ? undefined : v;
};

export const actions: Actions = {
	create: async ({ request, locals, params }) => {
		const f = await request.formData();
		const ruian = text(f, 'ruian_id');
		const { error, response } = await locals.api.POST('/v1/w/{ws}/sites', {
			params: { path: { ws: params.ws }, header: { 'Idempotency-Key': key(f) } },
			body: {
				ruian_id: ruian ? Number(ruian) : undefined,
				address_text: opt(f, 'address_text'),
				lat: num(f, 'lat'),
				lon: num(f, 'lon'),
				geofence_radius_m: int(f, 'geofence_radius_m'),
				access_note: opt(f, 'access_note')
			}
		});
		if (error) return failed(response, error, { form: 'create' });
		return { created: true };
	},
	update: async ({ request, locals, params }) => {
		const f = await request.formData();
		const { error, response } = await locals.api.PATCH('/v1/w/{ws}/sites/{site}', {
			params: { path: { ws: params.ws, site: text(f, 'site') }, header: { 'Idempotency-Key': key(f) } },
			body: {
				geofence_radius_m: int(f, 'geofence_radius_m'),
				access_note: text(f, 'access_note'),
				building_note: text(f, 'building_note')
			}
		});
		if (error) return failed(response, error, { form: text(f, 'site') });
	}
};
