// See https://svelte.dev/docs/kit/types#app.d.ts
import type { Me } from '@megajob/contracts';
import type { Api } from '#lib/server/api.js';

declare global {
	namespace App {
		interface Locals {
			/** Current user, null when anonymous. */
			me: Me | null;
			/** Api client bound to the user's session. */
			api: Api;
		}
	}
}

export {};
