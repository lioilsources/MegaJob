import type { Cookies } from '@sveltejs/kit';

/** HttpOnly cookie holding the opaque api session token. */
export const SESSION_COOKIE = 'megajob_session';

const base = { path: '/', httpOnly: true, sameSite: 'lax' } as const;

export function setSession(cookies: Cookies, token: string, expiresAt: string) {
	cookies.set(SESSION_COOKIE, token, { ...base, expires: new Date(expiresAt) });
}

export function clearSession(cookies: Cookies) {
	cookies.delete(SESSION_COOKIE, base);
}

/** Only same-site relative paths are accepted as post-login targets. */
export function safeNext(next: string | null | undefined, fallback = '/'): string {
	if (!next || !next.startsWith('/') || next.startsWith('//') || next.startsWith('/\\')) return fallback;
	return next;
}
