//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ProjectsApi {
  ProjectsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create a job on a site (owner, coordinator)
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
  /// * [ProjectCreate] projectCreate (required):
  Future<Response> createProjectWithHttpInfo(String ws, String idempotencyKey, ProjectCreate projectCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody = projectCreate;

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

  /// Create a job on a site (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ProjectCreate] projectCreate (required):
  Future<Project?> createProject(String ws, String idempotencyKey, ProjectCreate projectCreate,) async {
    final response = await createProjectWithHttpInfo(ws, idempotencyKey, projectCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Project',) as Project;
    
    }
    return null;
  }

  /// One job of the workspace
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> getProjectWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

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

  /// One job of the workspace
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Project?> getProject(String ws, String project,) async {
    final response = await getProjectWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Project',) as Project;
    
    }
    return null;
  }

  /// Invite a customer contact by SMS link (owner, coordinator)
  ///
  /// The contact joins the job when the invitation is accepted.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ContactInvite] contactInvite (required):
  Future<Response> inviteContactWithHttpInfo(String ws, String project, String idempotencyKey, ContactInvite contactInvite,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/contacts'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

    // ignore: prefer_final_locals
    Object? postBody = contactInvite;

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

  /// Invite a customer contact by SMS link (owner, coordinator)
  ///
  /// The contact joins the job when the invitation is accepted.
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ContactInvite] contactInvite (required):
  Future<Invite?> inviteContact(String ws, String project, String idempotencyKey, ContactInvite contactInvite,) async {
    final response = await inviteContactWithHttpInfo(ws, project, idempotencyKey, contactInvite,);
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

  /// Customer contacts of a job (owner, coordinator)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> listContactsWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/contacts'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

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

  /// Customer contacts of a job (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<List<ProjectContact>?> listContacts(String ws, String project,) async {
    final response = await listContactsWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ProjectContact>') as List)
        .cast<ProjectContact>()
        .toList(growable: false);

    }
    return null;
  }

  /// Jobs of the workspace, open ones first
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<Response> listProjectsWithHttpInfo(String ws,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects'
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

  /// Jobs of the workspace, open ones first
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<List<Project>?> listProjects(String ws,) async {
    final response = await listProjectsWithHttpInfo(ws,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Project>') as List)
        .cast<Project>()
        .toList(growable: false);

    }
    return null;
  }

  /// Remove a customer contact from a job (owner, coordinator)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] user (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> removeContactWithHttpInfo(String ws, String project, String user, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/contacts/{user}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project)
      .replaceAll('{user}', user);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Remove a customer contact from a job (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] user (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<void> removeContact(String ws, String project, String user, String idempotencyKey,) async {
    final response = await removeContactWithHttpInfo(ws, project, user, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Change title, site, dates or status of a job (owner, coordinator)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ProjectPatch] projectPatch (required):
  Future<Response> updateProjectWithHttpInfo(String ws, String project, String idempotencyKey, ProjectPatch projectPatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

    // ignore: prefer_final_locals
    Object? postBody = projectPatch;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Change title, site, dates or status of a job (owner, coordinator)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ProjectPatch] projectPatch (required):
  Future<Project?> updateProject(String ws, String project, String idempotencyKey, ProjectPatch projectPatch,) async {
    final response = await updateProjectWithHttpInfo(ws, project, idempotencyKey, projectPatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Project',) as Project;
    
    }
    return null;
  }
}
