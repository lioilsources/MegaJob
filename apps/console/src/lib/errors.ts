import { m } from '#lib/paraglide/messages.js';

/** Api problem codes the console explains; anything else is a generic error. */
const known: Record<string, () => string> = {
	// The console asks for an e-mail address only; whatever was typed
	// without an @ reaches the api as a phone number.
	invalid_phone: m.err_invalid_email,
	invalid_name: m.err_invalid_name,
	invalid_email: m.err_invalid_email,
	phone_or_email: m.err_email_required,
	email_unavailable: m.err_email_unavailable,
	invalid_code: m.err_invalid_code,
	code_expired: m.err_code_expired,
	too_many_attempts: m.err_too_many_attempts,
	too_many_codes: m.err_too_many_codes,
	resend_too_soon: m.err_resend_too_soon,
	too_many_invites: m.err_too_many_invites,
	invite_not_found: m.err_invite_not_found,
	invite_expired: m.err_invite_expired,
	invite_used: m.err_invite_used,
	invite_phone_mismatch: m.err_invite_phone_mismatch,
	not_found: m.err_not_found,
	forbidden: m.err_forbidden,
	outside_delegation: m.err_outside_delegation,
	node_has_shifts: m.err_node_has_shifts,
	shift_held: m.err_shift_held,
	shift_started: m.err_shift_started,
	reason_required: m.err_reason_required,
	invalid_window: m.err_invalid_window,
	invalid_dates: m.err_invalid_dates,
	invalid_move: m.err_invalid_move,
	unknown_trade_tag: m.err_unknown_trade_tag,
	unknown_member: m.err_unknown_member,
	location_required: m.err_location_required
};

/** Text for an api problem code; empty for no error. */
export function errorText(code: unknown): string {
	if (typeof code !== 'string' || code === '') return '';
	return (known[code] ?? m.err_generic)();
}
