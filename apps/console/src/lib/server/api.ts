import { API_URL } from '$app/env/private';
import { createClient } from '@megajob/contracts';

/** Server-side api client; the session token never reaches the browser. */
export function api(fetchFn: typeof fetch, token?: string | null) {
	const headers: Record<string, string> = {};
	if (token) headers.Authorization = `Bearer ${token}`;
	return createClient({ baseUrl: API_URL, fetch: fetchFn, headers });
}

export type Api = ReturnType<typeof api>;
