import { redirect } from '@sveltejs/kit';
import type { Handle } from '@sveltejs/kit/hooks';
import { sequence } from '@sveltejs/kit/hooks';
import { getTextDirection } from '#lib/paraglide/runtime.js';
import { paraglideMiddleware } from '#lib/paraglide/server.js';
import { api } from '#lib/server/api.js';
import { SESSION_COOKIE, clearSession } from '#lib/server/session.js';

const handleParaglide: Handle = ({ event, resolve }) =>
	paraglideMiddleware(event.request, ({ request, locale }) =>
		resolve(
			{ ...event, request },
			{
				transformPageChunk: ({ html }) =>
					html.replace('%paraglide.lang%', locale).replace('%paraglide.dir%', getTextDirection(locale))
			}
		)
	);

/** Resolves the session cookie into locals.me and guards private pages. */
const handleAuth: Handle = async ({ event, resolve }) => {
	const token = event.cookies.get(SESSION_COOKIE) ?? null;
	event.locals.me = null;
	event.locals.api = api(event.fetch, token);
	if (token) {
		try {
			const { data, response } = await event.locals.api.GET('/v1/me');
			if (data) event.locals.me = data;
			else if (response.status === 401) {
				clearSession(event.cookies);
				event.locals.api = api(event.fetch);
			}
		} catch {
			// api unreachable: treat as anonymous, pages show their own errors
		}
	}
	const path = event.url.pathname;
	const isPrivate = path === '/' || path === '/me' || path.startsWith('/w') || path.startsWith('/projects');
	if (isPrivate && !event.locals.me) {
		redirect(303, `/login?next=${encodeURIComponent(path + event.url.search)}`);
	}
	return resolve(event);
};

export const handle = sequence(handleParaglide, handleAuth);
