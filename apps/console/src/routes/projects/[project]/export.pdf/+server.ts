import { error } from '@sveltejs/kit';
import { getLocale } from '#lib/paraglide/runtime.js';
import type { RequestHandler } from './$types';

/** The diary of a followed job as PDF (A11), for its customer contact. */
export const GET: RequestHandler = async ({ locals, params }) => {
	const { data, response } = await locals.api.GET('/v1/projects/{project}/export.pdf', {
		params: { path: { project: params.project }, query: { lang: getLocale() } },
		parseAs: 'arrayBuffer'
	});
	if (!data) error(response.status === 401 ? 401 : response.status === 503 ? 503 : 404);
	return new Response(data, {
		headers: {
			'Content-Type': 'application/pdf',
			'Content-Disposition': `attachment; filename="denik-${params.project}.pdf"`,
			'Cache-Control': 'private, no-store'
		}
	});
};
