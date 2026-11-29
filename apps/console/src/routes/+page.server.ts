import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

/** Coordinators land in their workspaces, customers in their jobs. */
export const load: PageServerLoad = ({ locals }) => {
	redirect(303, locals.me?.workspaces.length ? '/w' : '/projects');
};
