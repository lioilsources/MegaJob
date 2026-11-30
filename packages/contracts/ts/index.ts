/**
 * Typed MegaJob API client. Types come from `schema.d.ts`, which is
 * generated from `openapi.yaml` by `npm run gen`; never edit it by hand.
 */
import createFetchClient, { type Client, type ClientOptions } from 'openapi-fetch';
import type { components, paths } from './schema.d.ts';

export type { components, paths };
export type Schemas = components['schemas'];
export type Health = Schemas['Health'];
export type Problem = Schemas['Problem'];
export type Me = Schemas['Me'];
export type Session = Schemas['Session'];
export type WorkspaceRole = Schemas['WorkspaceRole'];
export type Invite = Schemas['Invite'];
export type InvitePreview = Schemas['InvitePreview'];
export type InviteAccepted = Schemas['InviteAccepted'];
export type TradeTag = Schemas['TradeTag'];
export type Address = Schemas['Address'];
export type NetworkEntry = Schemas['NetworkEntry'];
export type Site = Schemas['Site'];
export type Project = Schemas['Project'];
export type ProjectContact = Schemas['ProjectContact'];
export type CustomerProject = Schemas['CustomerProject'];
export type Node = Schemas['Node'];
export type OutlineNode = Schemas['OutlineNode'];
export type Shift = Schemas['Shift'];
export type CraftShift = Schemas['CraftShift'];
export type Privacy = Schemas['Privacy'];
export type BusySlot = Schemas['BusySlot'];
export type PresenceCapture = Schemas['PresenceCapture'];
export type PresenceEvent = Schemas['PresenceEvent'];
export type Media = Schemas['Media'];
export type ProjectMedia = Schemas['ProjectMedia'];
export type DiaryEntry = Schemas['DiaryEntry'];
export type VoiceNote = Schemas['VoiceNote'];
export type CustomerShift = Schemas['CustomerShift'];
export type Notification = Schemas['Notification'];
export type Board = Schemas['Board'];
export type AuditEvent = Schemas['AuditEvent'];

/** Creates a typed client for the MegaJob API. */
export function createClient(options: ClientOptions = {}): Client<paths> {
  return createFetchClient<paths>(options);
}
