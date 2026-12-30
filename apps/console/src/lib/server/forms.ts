import { fail, redirect } from '@sveltejs/kit';

/** Form field helpers for actions. */
export function text(f: FormData, name: string): string {
	return String(f.get(name) ?? '').trim();
}

export function opt(f: FormData, name: string): string | undefined {
	return text(f, name) || undefined;
}

export function int(f: FormData, name: string): number | undefined {
	const v = text(f, name);
	if (v === '') return undefined;
	const n = Number(v);
	return Number.isFinite(n) ? Math.trunc(n) : undefined;
}

/** What was typed as a contact: an e-mail address (it has an @) or a phone number. */
export function address(f: FormData, name: string): { phone?: string; email?: string } {
	const v = text(f, name);
	return v.includes('@') ? { email: v } : { phone: v };
}

/**
 * The Idempotency-Key of a write. Each rendered form carries one (from the
 * page load, or a fresh one after a failure), so resending the same
 * submission repeats the same write.
 */
export function key(f: FormData): string {
	return text(f, 'key') || crypto.randomUUID();
}

/** What a failed action returns to its page. */
export interface Failure {
	code: string;
	/** Idempotency-Key for the corrected resubmission. */
	key: string;
	/** Which form on the page failed. */
	form?: string;
	shift?: string;
	phone?: string;
	sent?: boolean;
}

/** Turns an api failure into an action failure with the problem code. */
export function failed(response: Response, error: unknown, extra: Omit<Failure, 'code' | 'key'> = {}) {
	if (response.status === 401) redirect(303, '/login');
	const code = (error as { code?: string } | undefined)?.code ?? 'internal';
	const status = response.status >= 400 && response.status < 600 ? response.status : 500;
	// A failed write is corrected and sent again as a new write: new key.
	const out: Failure = { code, key: crypto.randomUUID(), ...extra };
	return fail(status, out);
}
