//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class MediaApi {
  MediaApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The job's diary as PDF (A11)
  ///
  /// Every day, verified times, photos, diary entries and transcripts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [Locale] lang:
  ///   Language of the document (cs, uk, en); default cs.
  Future<Response> exportProjectPdfWithHttpInfo(String ws, String project, { Locale? lang, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/export.pdf'
      .replaceAll('{ws}', ws)
      .replaceAll('{project}', project);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (lang != null) {
      queryParams.addAll(_queryParams('', 'lang', lang));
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

  /// The job's diary as PDF (A11)
  ///
  /// Every day, verified times, photos, diary entries and transcripts.
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  ///
  /// * [Locale] lang:
  ///   Language of the document (cs, uk, en); default cs.
  Future<MultipartFile?> exportProjectPdf(String ws, String project, { Locale? lang, }) async {
    final response = await exportProjectPdfWithHttpInfo(ws, project,  lang: lang, );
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

  /// The photo itself
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] media (required):
  Future<Response> getMediaContentWithHttpInfo(String ws, String media,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/media/{media}/content'
      .replaceAll('{ws}', ws)
      .replaceAll('{media}', media);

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

  /// The photo itself
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] media (required):
  Future<MultipartFile?> getMediaContent(String ws, String media,) async {
    final response = await getMediaContentWithHttpInfo(ws, media,);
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

  /// The recording itself
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] voice (required):
  Future<Response> getVoiceContentWithHttpInfo(String ws, String voice,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/voice/{voice}/content'
      .replaceAll('{ws}', ws)
      .replaceAll('{voice}', voice);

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

  /// The recording itself
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] voice (required):
  Future<MultipartFile?> getVoiceContent(String ws, String voice,) async {
    final response = await getVoiceContentWithHttpInfo(ws, voice,);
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

  /// Diary entries of a job, one per shift
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> listDiaryWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/diary'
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

  /// Diary entries of a job, one per shift
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<List<DiaryEntry>?> listDiary(String ws, String project,) async {
    final response = await listDiaryWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<DiaryEntry>') as List)
        .cast<DiaryEntry>()
        .toList(growable: false);

    }
    return null;
  }

  /// Photos of a job, with matches to other jobs (A6)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<Response> listProjectMediaWithHttpInfo(String ws, String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/projects/{project}/media'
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

  /// Photos of a job, with matches to other jobs (A6)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] project (required):
  Future<List<ProjectMedia>?> listProjectMedia(String ws, String project,) async {
    final response = await listProjectMediaWithHttpInfo(ws, project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ProjectMedia>') as List)
        .cast<ProjectMedia>()
        .toList(growable: false);

    }
    return null;
  }
}
