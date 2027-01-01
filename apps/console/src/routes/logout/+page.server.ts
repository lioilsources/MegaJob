import { redirect } from '@sveltejs/kit';
import { clearSession } from '#lib/server/session.js';
import type { Actions } from './$types';

export const actions: Actions = {
	// The api ends the session first, so the token stops working also for
	// someone who copied the cookie. The cookie goes either way: when the
	// api cannot be reached, the session ends by itself once it expires.
	default: async ({ cookies, locals }) => {
		try {
			await locals.api.POST('/v1/auth/logout', {
				params: { header: { 'Idempotency-Key': crypto.randomUUID() } }
			});
		} catch {
			// api unreachable
		}
		clearSession(cookies);
		redirect(303, '/login');
	}
};
