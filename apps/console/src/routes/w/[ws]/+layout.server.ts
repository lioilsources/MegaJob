import { error } from '@sveltejs/kit';
import type { LayoutServerLoad } from './$types';

/** The workspace must be the caller's; another one looks missing (B1). */
export const load: LayoutServerLoad = ({ locals, params }) => {
	const ws = locals.me?.workspaces.find((w) => w.id === params.ws);
	if (!ws) error(404);
	return { ws, manager: ws.role === 'owner' || ws.role === 'coordinator' };
};
