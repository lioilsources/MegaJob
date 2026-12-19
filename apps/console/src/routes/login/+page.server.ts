import { redirect } from '@sveltejs/kit';
import { getLocale } from '#lib/paraglide/runtime.js';
import { failed, key, text } from '#lib/server/forms.js';
import { safeNext, setSession } from '#lib/server/session.js';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals, url }) => {
	if (locals.me) redirect(303, safeNext(url.searchParams.get('next')));
	return { key: crypto.randomUUID() };
};

/** What the person typed: an e-mail address (it has an @) or a phone number. */
function address(login: string): { phone?: string; email?: string } {
	return login.includes('@') ? { email: login } : { phone: login };
}

export const actions: Actions = {
	request: async ({ request, locals }) => {
		const f = await request.formData();
		const phone = text(f, 'phone');
		const { error, response } = await locals.api.POST('/v1/auth/otp/request', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { ...address(phone), locale: getLocale() }
		});
		if (error) return failed(response, error, { phone });
		return { phone, sent: true };
	},
	verify: async ({ request, locals, cookies, url }) => {
		const f = await request.formData();
		const phone = text(f, 'phone');
		const { data, error, response } = await locals.api.POST('/v1/auth/otp/verify', {
			params: { header: { 'Idempotency-Key': key(f) } },
			body: { ...address(phone), code: text(f, 'code'), client: 'web', locale: getLocale() }
		});
		if (!data) return failed(response, error, { phone, sent: true });
		setSession(cookies, data.token, data.expires_at);
		redirect(303, safeNext(url.searchParams.get('next')));
	}
};
