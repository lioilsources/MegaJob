import { redirect } from '@sveltejs/kit';
import { clearSession } from '#lib/server/session.js';
import type { Actions } from './$types';

export const actions: Actions = {
	default: ({ cookies }) => {
		clearSession(cookies);
		redirect(303, '/login');
	}
};
