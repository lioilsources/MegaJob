import { m } from '#lib/paraglide/messages.js';

type Labels = Record<string, () => string>;

const label = (labels: Labels, v: string | undefined) => (v && labels[v] ? labels[v]() : (v ?? ''));

const projectStatus: Labels = {
	planned: m.status_planned,
	active: m.status_active,
	done: m.status_done,
	cancelled: m.status_cancelled
};
const nodeKind: Labels = {
	layer: m.kind_layer,
	package: m.kind_package,
	inspection: m.kind_inspection,
	delivery: m.kind_delivery,
	service: m.kind_service,
	approval: m.kind_approval,
	gate: m.kind_gate,
	wait: m.kind_wait
};
const nodeStatus: Labels = {
	planned: m.node_planned,
	ready: m.node_ready,
	in_progress: m.node_in_progress,
	done: m.node_done,
	cancelled: m.node_cancelled
};
const shiftStatus: Labels = {
	offered: m.shift_offered,
	held: m.shift_held,
	firm: m.shift_firm,
	en_route: m.shift_en_route,
	checked_in: m.shift_checked_in,
	checked_out: m.shift_checked_out,
	declined: m.shift_declined,
	released: m.shift_released,
	no_show: m.shift_no_show,
	cancelled: m.shift_cancelled
};
const shiftKind: Labels = {
	micro: m.shiftkind_micro,
	half: m.shiftkind_half,
	day: m.shiftkind_day,
	block_day: m.shiftkind_block_day
};
const contactRole: Labels = {
	manager: m.role_manager,
	resident: m.role_resident,
	trusted: m.role_trusted
};
const mediaKind: Labels = {
	before: m.mediakind_before,
	after: m.mediakind_after,
	problem: m.mediakind_problem,
	other: m.mediakind_other
};
const memberRole: Labels = {
	owner: m.role_owner,
	coordinator: m.role_coordinator,
	viewer: m.role_viewer
};

export const NODE_KINDS = Object.keys(nodeKind);
export const NODE_STATUSES = Object.keys(nodeStatus);
export const PROJECT_STATUSES = Object.keys(projectStatus);
export const SHIFT_KINDS = Object.keys(shiftKind);
export const CONTACT_ROLES = Object.keys(contactRole);

export const projectStatusLabel = (v?: string) => label(projectStatus, v);
export const nodeKindLabel = (v?: string) => label(nodeKind, v);
export const nodeStatusLabel = (v?: string) => label(nodeStatus, v);
export const shiftStatusLabel = (v?: string) => label(shiftStatus, v);
export const shiftKindLabel = (v?: string) => label(shiftKind, v);
export const contactRoleLabel = (v?: string) => label(contactRole, v);
export const memberRoleLabel = (v?: string) => label(memberRole, v);
export const mediaKindLabel = (v?: string) => label(mediaKind, v);

/** Clock time in Prague, where the jobs are (plan: times, never places). */
export const clock = (iso: string | undefined | null) =>
	iso ? new Intl.DateTimeFormat('cs', { hour: '2-digit', minute: '2-digit', timeZone: 'Europe/Prague' }).format(new Date(iso)) : '';
