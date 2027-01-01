import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';

const locales = ['cs', 'en', 'uk'] as const;
const catalog = Object.fromEntries(
	locales.map((l) => [
		l,
		JSON.parse(readFileSync(new URL(`../../messages/${l}.json`, import.meta.url), 'utf8')) as Record<string, string>
	])
);

describe('message catalog', () => {
	it('has the same keys in every language', () => {
		const keys = Object.keys(catalog.cs).sort();
		for (const l of locales) expect(Object.keys(catalog[l]).sort()).toEqual(keys);
	});

	// There is no SMS gateway: codes and invitations go by e-mail, and the
	// console says so everywhere.
	it('never speaks of an SMS', () => {
		for (const l of locales) {
			const named = Object.entries(catalog[l])
				.filter(([, text]) => /sms/i.test(text))
				.map(([key]) => key);
			expect(named).toEqual([]);
		}
	});

	it('asks for an e-mail address and the code from it', () => {
		for (const l of locales) {
			expect(catalog[l].login_email).toBe('E-mail');
			expect(catalog[l].login_code).toMatch(/e-mail/i);
			expect(catalog[l].network_empty).toMatch(/e-mail/i);
			expect(catalog[l].invite_sent).toMatch(/e-mail/i);
		}
	});
});
