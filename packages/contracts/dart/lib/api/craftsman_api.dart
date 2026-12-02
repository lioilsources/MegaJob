//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CraftsmanApi {
  CraftsmanApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Take an offered shift (Beru)
  ///
  /// offered becomes held, or firm when the freeze time has passed (C2).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> acceptShiftWithHttpInfo(String shift, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts/{shift}/accept'
      .replaceAll('{shift}', shift);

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

  /// Take an offered shift (Beru)
  ///
  /// offered becomes held, or firm when the freeze time has passed (C2).
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<CraftShift?> acceptShift(String shift, String idempotencyKey,) async {
    final response = await acceptShiftWithHttpInfo(shift, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CraftShift',) as CraftShift;
    
    }
    return null;
  }

  /// Decline an offered shift (Nemůžu)
  ///
  /// Declining has no effect on the craftsman beyond the audit record (C1).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> declineShiftWithHttpInfo(String shift, String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts/{shift}/decline'
      .replaceAll('{shift}', shift);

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

  /// Decline an offered shift (Nemůžu)
  ///
  /// Declining has no effect on the craftsman beyond the audit record (C1).
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<CraftShift?> declineShift(String shift, String idempotencyKey,) async {
    final response = await declineShiftWithHttpInfo(shift, idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CraftShift',) as CraftShift;
    
    }
    return null;
  }

  /// What coordinators see of the caller's other work
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getPrivacyWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/privacy';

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

  /// What coordinators see of the caller's other work
  Future<Privacy?> getPrivacy() async {
    final response = await getPrivacyWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Privacy',) as Privacy;
    
    }
    return null;
  }

  /// The caller's shifts across all workspaces (B2)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///   First day; default today.
  ///
  /// * [DateTime] to:
  ///   Last day; default 14 days after from, at most 62.
  Future<Response> listMyShiftsWithHttpInfo({ DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// The caller's shifts across all workspaces (B2)
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///   First day; default today.
  ///
  /// * [DateTime] to:
  ///   Last day; default 14 days after from, at most 62.
  Future<List<CraftShift>?> listMyShifts({ DateTime? from, DateTime? to, }) async {
    final response = await listMyShiftsWithHttpInfo( from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CraftShift>') as List)
        .cast<CraftShift>()
        .toList(growable: false);

    }
    return null;
  }

  /// Record an arrival, departure or check on site
  ///
  /// Capture, then verify (plan 12, A1–A4). The server checks the site's radius and discards the coordinates: they are never stored, logged or returned. A capture sent late from the app's queue keeps its captured_at and is marked late_sync. Repeating an Idempotency-Key answers the stored event. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [PresenceCapture] presenceCapture (required):
  Future<Response> recordPresenceWithHttpInfo(String shift, String idempotencyKey, PresenceCapture presenceCapture,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts/{shift}/presence'
      .replaceAll('{shift}', shift);

    // ignore: prefer_final_locals
    Object? postBody = presenceCapture;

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

  /// Record an arrival, departure or check on site
  ///
  /// Capture, then verify (plan 12, A1–A4). The server checks the site's radius and discards the coordinates: they are never stored, logged or returned. A capture sent late from the app's queue keeps its captured_at and is marked late_sync. Repeating an Idempotency-Key answers the stored event. 
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [PresenceCapture] presenceCapture (required):
  Future<PresenceEvent?> recordPresence(String shift, String idempotencyKey, PresenceCapture presenceCapture,) async {
    final response = await recordPresenceWithHttpInfo(shift, idempotencyKey, presenceCapture,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'PresenceEvent',) as PresenceEvent;
    
    }
    return null;
  }

  /// Release a held or firm shift
  ///
  /// Released from held with one tap; from firm a reason is required. Coordinators are notified (C3).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ShiftRelease] shiftRelease:
  Future<Response> releaseShiftWithHttpInfo(String shift, String idempotencyKey, { ShiftRelease? shiftRelease, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts/{shift}/release'
      .replaceAll('{shift}', shift);

    // ignore: prefer_final_locals
    Object? postBody = shiftRelease;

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

  /// Release a held or firm shift
  ///
  /// Released from held with one tap; from firm a reason is required. Coordinators are notified (C3).
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [ShiftRelease] shiftRelease:
  Future<CraftShift?> releaseShift(String shift, String idempotencyKey, { ShiftRelease? shiftRelease, }) async {
    final response = await releaseShiftWithHttpInfo(shift, idempotencyKey,  shiftRelease: shiftRelease, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CraftShift',) as CraftShift;
    
    }
    return null;
  }

  /// Change what coordinators see of the caller's other work
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [PrivacyPatch] privacyPatch (required):
  Future<Response> updatePrivacyWithHttpInfo(String idempotencyKey, PrivacyPatch privacyPatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me/privacy';

    // ignore: prefer_final_locals
    Object? postBody = privacyPatch;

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

  /// Change what coordinators see of the caller's other work
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [PrivacyPatch] privacyPatch (required):
  Future<Privacy?> updatePrivacy(String idempotencyKey, PrivacyPatch privacyPatch,) async {
    final response = await updatePrivacyWithHttpInfo(idempotencyKey, privacyPatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Privacy',) as Privacy;
    
    }
    return null;
  }

  /// Upload a photo taken with the app's camera during the shift
  ///
  /// Media come only from the app's camera (hard rule 3, A5): the photo must be captured on the shift's day by the craftsman on the shift. The server computes sha256 and a perceptual hash and marks a match with a photo of another shift (A6). Repeating an Idempotency-Key answers the stored media. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [MultipartFile] file (required):
  ///   JPEG from the app's camera, at most 12 MB.
  ///
  /// * [MediaKind] kind (required):
  ///
  /// * [DateTime] capturedAt (required):
  Future<Response> uploadMediaWithHttpInfo(String shift, String idempotencyKey, MultipartFile file, MediaKind kind, DateTime capturedAt,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/shifts/{shift}/media'
      .replaceAll('{shift}', shift);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    headerParams[r'Idempotency-Key'] = parameterToString(idempotencyKey);

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (file != null) {
      hasFields = true;
      mp.fields[r'file'] = file.field;
      mp.files.add(file);
    }
    if (kind != null) {
      hasFields = true;
      mp.fields[r'kind'] = parameterToString(kind);
    }
    if (capturedAt != null) {
      hasFields = true;
      mp.fields[r'captured_at'] = parameterToString(capturedAt);
    }
    if (hasFields) {
      postBody = mp;
    }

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

  /// Upload a photo taken with the app's camera during the shift
  ///
  /// Media come only from the app's camera (hard rule 3, A5): the photo must be captured on the shift's day by the craftsman on the shift. The server computes sha256 and a perceptual hash and marks a match with a photo of another shift (A6). Repeating an Idempotency-Key answers the stored media. 
  ///
  /// Parameters:
  ///
  /// * [String] shift (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [MultipartFile] file (required):
  ///   JPEG from the app's camera, at most 12 MB.
  ///
  /// * [MediaKind] kind (required):
  ///
  /// * [DateTime] capturedAt (required):
  Future<Media?> uploadMedia(String shift, String idempotencyKey, MultipartFile file, MediaKind kind, DateTime capturedAt,) async {
    final response = await uploadMediaWithHttpInfo(shift, idempotencyKey, file, kind, capturedAt,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Media',) as Media;
    
    }
    return null;
  }
}
