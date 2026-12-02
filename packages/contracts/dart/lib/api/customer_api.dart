//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CustomerApi {
  CustomerApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The diary of a followed job as PDF (A11)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [Locale] lang:
  ///   Language of the document (cs, uk, en); default cs.
  Future<Response> exportMyProjectPdfWithHttpInfo(String project, { Locale? lang, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects/{project}/export.pdf'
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

  /// The diary of a followed job as PDF (A11)
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [Locale] lang:
  ///   Language of the document (cs, uk, en); default cs.
  Future<MultipartFile?> exportMyProjectPdf(String project, { Locale? lang, }) async {
    final response = await exportMyProjectPdfWithHttpInfo(project,  lang: lang, );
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

  /// Outline of a job the caller follows as a customer contact (C4)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  Future<Response> getMyOutlineWithHttpInfo(String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects/{project}/outline'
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

  /// Outline of a job the caller follows as a customer contact (C4)
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  Future<List<OutlineNode>?> getMyOutline(String project,) async {
    final response = await getMyOutlineWithHttpInfo(project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<OutlineNode>') as List)
        .cast<OutlineNode>()
        .toList(growable: false);

    }
    return null;
  }

  /// One job the caller follows as a customer contact
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  Future<Response> getMyProjectWithHttpInfo(String project,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects/{project}'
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

  /// One job the caller follows as a customer contact
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  Future<CustomerProject?> getMyProject(String project,) async {
    final response = await getMyProjectWithHttpInfo(project,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomerProject',) as CustomerProject;
    
    }
    return null;
  }

  /// A photo of the job for its customer contact
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [String] media (required):
  Future<Response> getMyProjectPhotoWithHttpInfo(String project, String media,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects/{project}/media/{media}/content'
      .replaceAll('{project}', project)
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

  /// A photo of the job for its customer contact
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [String] media (required):
  Future<MultipartFile?> getMyProjectPhoto(String project, String media,) async {
    final response = await getMyProjectPhotoWithHttpInfo(project, media,);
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

  /// The job's days for its customer contact (today and the diary)
  ///
  /// Who works when, arrival and departure times, the diary entry, photos and transcripts. Never a place (A8). Default range: 30 days back to 7 days ahead. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> listMyProjectShiftsWithHttpInfo(String project, { DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects/{project}/shifts'
      .replaceAll('{project}', project);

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

  /// The job's days for its customer contact (today and the diary)
  ///
  /// Who works when, arrival and departure times, the diary entry, photos and transcripts. Never a place (A8). Default range: 30 days back to 7 days ahead. 
  ///
  /// Parameters:
  ///
  /// * [String] project (required):
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<List<CustomerShift>?> listMyProjectShifts(String project, { DateTime? from, DateTime? to, }) async {
    final response = await listMyProjectShiftsWithHttpInfo(project,  from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CustomerShift>') as List)
        .cast<CustomerShift>()
        .toList(growable: false);

    }
    return null;
  }

  /// Jobs the caller follows as a customer contact
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listMyProjectsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/projects';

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

  /// Jobs the caller follows as a customer contact
  Future<List<CustomerProject>?> listMyProjects() async {
    final response = await listMyProjectsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<CustomerProject>') as List)
        .cast<CustomerProject>()
        .toList(growable: false);

    }
    return null;
  }
}
