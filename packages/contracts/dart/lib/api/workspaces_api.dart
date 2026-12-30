//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class WorkspacesApi {
  WorkspacesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Accept an invitation with the invited phone number
  ///
  /// Accepting twice answers the same. No IČO is needed (B5).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> acceptInviteWithHttpInfo(String token, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/invites/{token}/accept'
      .replaceAll('{token}', token);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Accept an invitation with the invited phone number
  ///
  /// Accepting twice answers the same. No IČO is needed (B5).
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<InviteAccepted?> acceptInvite(String token, String idempotencyKey,) async {
    final response = await acceptInviteWithHttpInfo(token, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InviteAccepted',) as InviteAccepted;
    
    }
    return null;
  }

  /// Invite a craftsman or a colleague by a link sent to their e-mail or phone (owner, coordinator)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [InviteCreate] inviteCreate (required):
  Future<Response> createInviteWithHttpInfo(String ws, String idempotencyKey, InviteCreate inviteCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/invites'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody = inviteCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Invite a craftsman or a colleague by a link sent to their e-mail or phone (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [InviteCreate] inviteCreate (required):
  Future<Invite?> createInvite(String ws, String idempotencyKey, InviteCreate inviteCreate,) async {
    final response = await createInviteWithHttpInfo(ws, idempotencyKey, inviteCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Invite',) as Invite;
    
    }
    return null;
  }

  /// Create a workspace; the caller becomes its owner
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [WorkspaceCreate] workspaceCreate (required):
  Future<Response> createWorkspaceWithHttpInfo(String idempotencyKey, WorkspaceCreate workspaceCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/workspaces';

    // ignore: prefer_final_locals
    Object? postBody = workspaceCreate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Create a workspace; the caller becomes its owner
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [WorkspaceCreate] workspaceCreate (required):
  Future<WorkspaceRole?> createWorkspace(String idempotencyKey, WorkspaceCreate workspaceCreate,) async {
    final response = await createWorkspaceWithHttpInfo(idempotencyKey, workspaceCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'WorkspaceRole',) as WorkspaceRole;
    
    }
    return null;
  }

  /// All data of the workspace in one ZIP (B7)
  ///
  /// JSON of every table of the workspace (jobs, sites, contacts, outline, shifts, presence, diary, media, voice notes, audit) and the photos and recordings themselves. Owners only. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<Response> exportWorkspaceWithHttpInfo(String ws,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/export'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// All data of the workspace in one ZIP (B7)
  ///
  /// JSON of every table of the workspace (jobs, sites, contacts, outline, shifts, presence, diary, media, voice notes, audit) and the photos and recordings themselves. Owners only. 
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<MultipartFile?> exportWorkspace(String ws,) async {
    final response = await exportWorkspaceWithHttpInfo(ws,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'MultipartFile',) as MultipartFile;
    
    }
    return null;
  }

  /// What the SMS link invites to (no sign-in needed)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  Future<Response> getInviteWithHttpInfo(String token,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/invites/{token}'
      .replaceAll('{token}', token);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// What the SMS link invites to (no sign-in needed)
  ///
  /// Parameters:
  ///
  /// * [String] token (required):
  Future<InvitePreview?> getInvite(String token,) async {
    final response = await getInviteWithHttpInfo(token,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvitePreview',) as InvitePreview;
    
    }
    return null;
  }

  /// A fresh link of an open invitation, to hand over without SMS (owner, coordinator)
  ///
  /// Only the hash of a link is stored, so a link cannot be shown again: every call replaces it and the links issued before, the one sent by SMS too, stop working. The answer is shown once and stored nowhere; a retry with the same Idempotency-Key issues one more link. Audited as invite.link with its author. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] invite (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> issueInviteLinkWithHttpInfo(String ws, String invite, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/invites/{invite}/link'
      .replaceAll('{ws}', ws)
      .replaceAll('{invite}', invite);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// A fresh link of an open invitation, to hand over without SMS (owner, coordinator)
  ///
  /// Only the hash of a link is stored, so a link cannot be shown again: every call replaces it and the links issued before, the one sent by SMS too, stop working. The answer is shown once and stored nowhere; a retry with the same Idempotency-Key issues one more link. Audited as invite.link with its author. 
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] invite (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<InviteLink?> issueInviteLink(String ws, String invite, String idempotencyKey,) async {
    final response = await issueInviteLinkWithHttpInfo(ws, invite, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InviteLink',) as InviteLink;
    
    }
    return null;
  }

  /// Who changed what and why, newest first (A12)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] entityId:
  ///   Only the events of one shift, job or other entity.
  ///
  /// * [DateTime] before:
  ///   Events older than this time (paging).
  Future<Response> listAuditWithHttpInfo(String ws, { String? entityId, DateTime? before, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/audit'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (entityId != null) {
      queryParams.addAll(_queryParams('', 'entity_id', entityId));
    }
    if (before != null) {
      queryParams.addAll(_queryParams('', 'before', before));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Who changed what and why, newest first (A12)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] entityId:
  ///   Only the events of one shift, job or other entity.
  ///
  /// * [DateTime] before:
  ///   Events older than this time (paging).
  Future<List<AuditEvent>?> listAudit(String ws, { String? entityId, DateTime? before, }) async {
    final response = await listAuditWithHttpInfo(ws,  entityId: entityId, before: before, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<AuditEvent>') as List)
        .cast<AuditEvent>()
        .toList(growable: false);

    }
    return null;
  }

  /// Invitations of a workspace (owner, coordinator)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<Response> listInvitesWithHttpInfo(String ws,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/invites'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Invitations of a workspace (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<List<Invite>?> listInvites(String ws,) async {
    final response = await listInvitesWithHttpInfo(ws,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Invite>') as List)
        .cast<Invite>()
        .toList(growable: false);

    }
    return null;
  }

  /// Workspaces of the caller with the caller's role
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listWorkspacesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/workspaces';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Workspaces of the caller with the caller's role
  Future<List<WorkspaceRole>?> listWorkspaces() async {
    final response = await listWorkspacesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<WorkspaceRole>') as List)
        .cast<WorkspaceRole>()
        .toList(growable: false);

    }
    return null;
  }
}
