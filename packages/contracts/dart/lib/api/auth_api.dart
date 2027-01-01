//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class AuthApi {
  AuthApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The signed-in user, global roles and workspace roles
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getMeWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me';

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

  /// The signed-in user, global roles and workspace roles
  Future<Me?> getMe() async {
    final response = await getMeWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Me',) as Me;
    
    }
    return null;
  }

  /// End the caller's session
  ///
  /// Signs this device out on the server: the session of the bearer token is revoked and the token stops working at once, also for anyone who copied it. Other devices of the same person stay signed in. A repeated sign-in request of the ended session answers `session_ended`. Signing out never fails for the caller: a token that is missing, unknown, expired or already revoked answers 204 as well. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<Response> logoutWithHttpInfo(String idempotencyKey,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/logout';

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

  /// End the caller's session
  ///
  /// Signs this device out on the server: the session of the bearer token is revoked and the token stops working at once, also for anyone who copied it. Other devices of the same person stay signed in. A repeated sign-in request of the ended session answers `session_ended`. Signing out never fails for the caller: a token that is missing, unknown, expired or already revoked answers 204 as well. 
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  Future<void> logout(String idempotencyKey,) async {
    final response = await logoutWithHttpInfo(idempotencyKey,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Send a one-time sign-in code to a phone (SMS) or to an e-mail address
  ///
  /// Give exactly one of phone and email. The answer does not reveal whether the address has an account. A phone's account is created on the first successful verification. An e-mail address gets a code only if it already belongs to a user, was invited, or the server lists it for sign-up; any other address gets the same answer and no message. A repeated request with the same Idempotency-Key returns the first answer and sends no second message. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [OtpRequest] otpRequest (required):
  Future<Response> requestOtpWithHttpInfo(String idempotencyKey, OtpRequest otpRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/otp/request';

    // ignore: prefer_final_locals
    Object? postBody = otpRequest;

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

  /// Send a one-time sign-in code to a phone (SMS) or to an e-mail address
  ///
  /// Give exactly one of phone and email. The answer does not reveal whether the address has an account. A phone's account is created on the first successful verification. An e-mail address gets a code only if it already belongs to a user, was invited, or the server lists it for sign-up; any other address gets the same answer and no message. A repeated request with the same Idempotency-Key returns the first answer and sends no second message. 
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [OtpRequest] otpRequest (required):
  Future<OtpRequested?> requestOtp(String idempotencyKey, OtpRequest otpRequest,) async {
    final response = await requestOtpWithHttpInfo(idempotencyKey, otpRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'OtpRequested',) as OtpRequested;
    
    }
    return null;
  }

  /// Change the caller's own name
  ///
  /// The name is what coordinators, crews and customers see instead of the phone number. A craftsman's own entry in the networks follows it (a crew named otherwise keeps its name). Audited as user.name; the audit holds no name. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [MePatch] mePatch (required):
  Future<Response> updateMeWithHttpInfo(String idempotencyKey, MePatch mePatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/me';

    // ignore: prefer_final_locals
    Object? postBody = mePatch;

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

  /// Change the caller's own name
  ///
  /// The name is what coordinators, crews and customers see instead of the phone number. A craftsman's own entry in the networks follows it (a crew named otherwise keeps its name). Audited as user.name; the audit holds no name. 
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [MePatch] mePatch (required):
  Future<Me?> updateMe(String idempotencyKey, MePatch mePatch,) async {
    final response = await updateMeWithHttpInfo(idempotencyKey, mePatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Me',) as Me;
    
    }
    return null;
  }

  /// Exchange the code for a session
  ///
  /// A repeated request with the same Idempotency-Key (the first answer was lost) returns a fresh token for the same session; the earlier token stops working. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [OtpVerify] otpVerify (required):
  Future<Response> verifyOtpWithHttpInfo(String idempotencyKey, OtpVerify otpVerify,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/auth/otp/verify';

    // ignore: prefer_final_locals
    Object? postBody = otpVerify;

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

  /// Exchange the code for a session
  ///
  /// A repeated request with the same Idempotency-Key (the first answer was lost) returns a fresh token for the same session; the earlier token stops working. 
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [OtpVerify] otpVerify (required):
  Future<Session?> verifyOtp(String idempotencyKey, OtpVerify otpVerify,) async {
    final response = await verifyOtpWithHttpInfo(idempotencyKey, otpVerify,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Session',) as Session;
    
    }
    return null;
  }
}
