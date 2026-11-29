import { error } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';

/** A job its customer contact follows: status and outline (C4). */
export const load: PageServerLoad = async ({ locals, params }) => {
	const path = { path: { project: params.project } };
	const [project, outline] = await Promise.all([
		locals.api.GET('/v1/projects/{project}', { params: path }),
		locals.api.GET('/v1/projects/{project}/outline', { params: path })
	]);
	if (!project.data) error(404);
	return { project: project.data, outline: outline.data ?? [] };
};
