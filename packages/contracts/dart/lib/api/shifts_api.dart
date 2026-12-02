//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ShiftsApi {
  ShiftsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Offer a shift to a craftsman of the network (owner, coordinator)
  ///
  /// A new shift is offered (C1). The craftsman accepts or declines; declining has no effect.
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
  /// * [ShiftCreate] shiftCreate (required):
  Future<Response> createShiftWithHttpInfo(String ws, String project, String idempotencyKey, ShiftCreate shiftCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/shifts'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

    // ignore: prefer_final_locals
    Object? postBody = shiftCreate;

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

  /// Offer a shift to a craftsman of the network (owner, coordinator)
  ///
  /// A new shift is offered (C1). The craftsman accepts or declines; declining has no effect.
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
  /// * [ShiftCreate] shiftCreate (required):
  Future<Shift?> createShift(String ws, String project, String idempotencyKey, ShiftCreate shiftCreate,) async {
    final response = await createShiftWithHttpInfo(ws, project, idempotencyKey, shiftCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Shift',) as Shift;
    
    }
    return null;
  }

  /// Nástěnka — the workspace's shifts of one day and unread alerts (A10)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [DateTime] day:
  ///   Default today (Prague).
  Future<Response> getBoardWithHttpInfo(String ws, { DateTime? day, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/board'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (day != null) {
      queryParams.addAll(_queryParams('', 'day', day));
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

  /// Nástěnka — the workspace's shifts of one day and unread alerts (A10)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [DateTime] day:
  ///   Default today (Prague).
  Future<Board?> getBoard(String ws, { DateTime? day, }) async {
    final response = await getBoardWithHttpInfo(ws,  day: day, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Board',) as Board;
    
    }
    return null;
  }

  /// Shifts of a job by day and time
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> listShiftsWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/shifts'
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

  /// Shifts of a job by day and time
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<List<Shift>?> listShifts(String ws, String project,) async {
    final response = await listShiftsWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Shift>') as List)
        .cast<Shift>()
        .toList(growable: false);

    }
    return null;
  }

  /// Change, offer again or cancel a shift (owner, coordinator)
  ///
  /// Date, time and craftsman change only while nobody holds the shift (offered, declined, released). Another craftsman for a declined or released shift offers it again. Cancelling needs a reason. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ShiftPatch] shiftPatch (required):
  Future<Response> updateShiftWithHttpInfo(String ws, String project, String shift, String idempotencyKey, ShiftPatch shiftPatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/shifts/{shift}'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project)
      .replaceAll('{shift}', shift);

    // ignore: prefer_final_locals
    Object? postBody = shiftPatch;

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

  /// Change, offer again or cancel a shift (owner, coordinator)
  ///
  /// Date, time and craftsman change only while nobody holds the shift (offered, declined, released). Another craftsman for a declined or released shift offers it again. Cancelling needs a reason. 
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ShiftPatch] shiftPatch (required):
  Future<Shift?> updateShift(String ws, String project, String shift, String idempotencyKey, ShiftPatch shiftPatch,) async {
    final response = await updateShiftWithHttpInfo(ws, project, shift, idempotencyKey, shiftPatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Shift',) as Shift;
    
    }
    return null;
  }
}
