//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

import 'package:megajob_api/api.dart';
import 'package:test/test.dart';


/// tests for WorkspacesApi
void main() {
  // final instance = WorkspacesApi();

  group('tests for WorkspacesApi', () {
    // Accept an invitation with the invited phone number
    //
    // Accepting twice answers the same. No IČO is needed (B5).
    //
    //Future<InviteAccepted> acceptInvite(String token, String idempotencyKey) async
    test('test acceptInvite', () async {
      // TODO
    });

    // Invite a craftsman or a colleague by SMS link (owner, coordinator)
    //
    //Future<Invite> createInvite(String ws, String idempotencyKey, InviteCreate inviteCreate) async
    test('test createInvite', () async {
      // TODO
    });

    // Create a workspace; the caller becomes its owner
    //
    //Future<WorkspaceRole> createWorkspace(String idempotencyKey, WorkspaceCreate workspaceCreate) async
    test('test createWorkspace', () async {
      // TODO
    });

    // What the SMS link invites to (no sign-in needed)
    //
    //Future<InvitePreview> getInvite(String token) async
    test('test getInvite', () async {
      // TODO
    });

    // Invitations of a workspace (owner, coordinator)
    //
    //Future<List<Invite>> listInvites(String ws) async
    test('test listInvites', () async {
      // TODO
    });

    // Workspaces of the caller with the caller's role
    //
    //Future<List<WorkspaceRole>> listWorkspaces() async
    test('test listWorkspaces', () async {
      // TODO
    });

  });
}
