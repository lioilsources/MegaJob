//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class OutlineApi {
  OutlineApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Insert a node anywhere in the outline, also into a running job (B3)
  ///
  /// A crew lead may insert only below a node delegated to its crew (B6).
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
  /// * [NodeCreate] nodeCreate (required):
  Future<Response> createNodeWithHttpInfo(String ws, String project, String idempotencyKey, NodeCreate nodeCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/nodes'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

    // ignore: prefer_final_locals
    Object? postBody = nodeCreate;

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

  /// Insert a node anywhere in the outline, also into a running job (B3)
  ///
  /// A crew lead may insert only below a node delegated to its crew (B6).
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
  /// * [NodeCreate] nodeCreate (required):
  Future<Node?> createNode(String ws, String project, String idempotencyKey, NodeCreate nodeCreate,) async {
    final response = await createNodeWithHttpInfo(ws, project, idempotencyKey, nodeCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Node',) as Node;
    
    }
    return null;
  }

  /// Delete a node with everything below it
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> deleteNodeWithHttpInfo(String ws, String project, String node, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/nodes/{node}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project)
      .replaceAll('{node}', node);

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

  /// Delete a node with everything below it
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<void> deleteNode(String ws, String project, String node, String idempotencyKey,) async {
    final response = await deleteNodeWithHttpInfo(ws, project, node, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Outline of a job as a flat list (members; a crew lead sees its delegated part)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> listNodesWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/nodes'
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

  /// Outline of a job as a flat list (members; a crew lead sees its delegated part)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<List<Node>?> listNodes(String ws, String project,) async {
    final response = await listNodesWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Node>') as List)
        .cast<Node>()
        .toList(growable: false);

    }
    return null;
  }

  /// Move a node under another parent or to another position
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NodeMove] nodeMove (required):
  Future<Response> moveNodeWithHttpInfo(String ws, String project, String node, String idempotencyKey, NodeMove nodeMove,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/nodes/{node}/move'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project)
      .replaceAll('{node}', node);

    // ignore: prefer_final_locals
    Object? postBody = nodeMove;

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

  /// Move a node under another parent or to another position
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NodeMove] nodeMove (required):
  Future<Node?> moveNode(String ws, String project, String node, String idempotencyKey, NodeMove nodeMove,) async {
    final response = await moveNodeWithHttpInfo(ws, project, node, idempotencyKey, nodeMove,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Node',) as Node;
    
    }
    return null;
  }

  /// Change a node; only owners and coordinators delegate
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NodePatch] nodePatch (required):
  Future<Response> updateNodeWithHttpInfo(String ws, String project, String node, String idempotencyKey, NodePatch nodePatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/nodes/{node}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project)
      .replaceAll('{node}', node);

    // ignore: prefer_final_locals
    Object? postBody = nodePatch;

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

  /// Change a node; only owners and coordinators delegate
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] node (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NodePatch] nodePatch (required):
  Future<Node?> updateNode(String ws, String project, String node, String idempotencyKey, NodePatch nodePatch,) async {
    final response = await updateNodeWithHttpInfo(ws, project, node, idempotencyKey, nodePatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Node',) as Node;
    
    }
    return null;
  }
}
