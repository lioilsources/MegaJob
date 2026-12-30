import { redirect } from '@sveltejs/kit';
import { getLocale } from '#lib/paraglide/runtime.js';
import { address, failed, key, text } from '#lib/server/forms.js';
import { safeNext, setSession } from '#lib/server/session.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals, url }) => {
	if (locals.me) redirect(303, safeNext(url.searchParams.get('next')));
	return { key: crypto.randomUUID() };
};

export const actions: Actions = {
	request: async ({ request, locals }) => {
		const f = await request.formData();
		const phone = text(f, 'phone');
		const { error, response } = await locals.api.POST('/v1/auth/otp/request', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { ...address(f, 'phone'), locale: getLocale() }
		});
		if (error) return failed(response, error, { phone });
		return { phone, sent: true };
	},
	verify: async ({ request, locals, cookies, url }) => {
		const f = await request.formData();
		const phone = text(f, 'phone');
		const { data, error, response } = await locals.api.POST('/v1/auth/otp/verify', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { ...address(f, 'phone'), code: text(f, 'code'), client: 'web', locale: getLocale() }
		});
		if (!data) return failed(response, error, { phone, sent: true });
		setSession(cookies, data.token, data.expires_at);
		redirect(303, safeNext(url.searchParams.get('next')));
	}
};
