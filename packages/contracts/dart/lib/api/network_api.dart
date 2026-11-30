//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class NetworkApi {
  NetworkApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Add a site from a RÚIAN address or a map point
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
  /// * [SiteCreate] siteCreate (required):
  Future<Response> createSiteWithHttpInfo(String ws, String idempotencyKey, SiteCreate siteCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/sites'
      .replaceAll('{ws}', ws);

    // ignore: prefer_final_locals
    Object? postBody = siteCreate;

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

  /// Add a site from a RÚIAN address or a map point
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [SiteCreate] siteCreate (required):
  Future<Site?> createSite(String ws, String idempotencyKey, SiteCreate siteCreate,) async {
    final response = await createSiteWithHttpInfo(ws, idempotencyKey, siteCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Site',) as Site;
    
    }
    return null;
  }

  /// Add a trade to a workspace and use it at once (B4)
  ///
  /// A label that matches an existing visible trade or synonym returns that trade.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [TradeTagCreate] tradeTagCreate (required):
  Future<Response> createTradeTagWithHttpInfo(String idempotencyKey, TradeTagCreate tradeTagCreate,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/trade-tags';

    // ignore: prefer_final_locals
    Object? postBody = tradeTagCreate;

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

  /// Add a trade to a workspace and use it at once (B4)
  ///
  /// A label that matches an existing visible trade or synonym returns that trade.
  ///
  /// Parameters:
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [TradeTagCreate] tradeTagCreate (required):
  Future<TradeTag?> createTradeTag(String idempotencyKey, TradeTagCreate tradeTagCreate,) async {
    final response = await createTradeTagWithHttpInfo(idempotencyKey, tradeTagCreate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TradeTag',) as TradeTag;
    
    }
    return null;
  }

  /// Craftsmen in the workspace's network (added by invitation)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<Response> listNetworkWithHttpInfo(String ws,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/providers'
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

  /// Craftsmen in the workspace's network (added by invitation)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<List<NetworkEntry>?> listNetwork(String ws,) async {
    final response = await listNetworkWithHttpInfo(ws,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<NetworkEntry>') as List)
        .cast<NetworkEntry>()
        .toList(growable: false);

    }
    return null;
  }

  /// When a craftsman of the network is busy elsewhere, only as time (B2)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] provider (required):
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> listProviderBusyWithHttpInfo(String ws, String provider, { DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/providers/{provider}/busy'
      .replaceAll('{ws}', ws)
      .replaceAll('{provider}', provider);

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

  /// When a craftsman of the network is busy elsewhere, only as time (B2)
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] provider (required):
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<List<BusySlot>?> listProviderBusy(String ws, String provider, { DateTime? from, DateTime? to, }) async {
    final response = await listProviderBusyWithHttpInfo(ws, provider,  from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<BusySlot>') as List)
        .cast<BusySlot>()
        .toList(growable: false);

    }
    return null;
  }

  /// Sites of the workspace
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<Response> listSitesWithHttpInfo(String ws,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/sites'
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

  /// Sites of the workspace
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  Future<List<Site>?> listSites(String ws,) async {
    final response = await listSitesWithHttpInfo(ws,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Site>') as List)
        .cast<Site>()
        .toList(growable: false);

    }
    return null;
  }

  /// Trades, global ones and those of my workspaces
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listTradeTagsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/v1/trade-tags';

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

  /// Trades, global ones and those of my workspaces
  Future<List<TradeTag>?> listTradeTags() async {
    final response = await listTradeTagsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<TradeTag>') as List)
        .cast<TradeTag>()
        .toList(growable: false);

    }
    return null;
  }

  /// Search RÚIAN addresses
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  Future<Response> searchAddressesWithHttpInfo(String q,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/addresses';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'q', q));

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

  /// Search RÚIAN addresses
  ///
  /// Parameters:
  ///
  /// * [String] q (required):
  Future<List<Address>?> searchAddresses(String q,) async {
    final response = await searchAddressesWithHttpInfo(q,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Address>') as List)
        .cast<Address>()
        .toList(growable: false);

    }
    return null;
  }

  /// Change the workspace's private view of a craftsman
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] provider (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NetworkPatch] networkPatch (required):
  Future<Response> updateNetworkEntryWithHttpInfo(String ws, String provider, String idempotencyKey, NetworkPatch networkPatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/providers/{provider}'
      .replaceAll('{ws}', ws)
      .replaceAll('{provider}', provider);

    // ignore: prefer_final_locals
    Object? postBody = networkPatch;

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

  /// Change the workspace's private view of a craftsman
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] provider (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [NetworkPatch] networkPatch (required):
  Future<NetworkEntry?> updateNetworkEntry(String ws, String provider, String idempotencyKey, NetworkPatch networkPatch,) async {
    final response = await updateNetworkEntryWithHttpInfo(ws, provider, idempotencyKey, networkPatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'NetworkEntry',) as NetworkEntry;
    
    }
    return null;
  }

  /// Change geofence radius and notes of a site
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] site (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [SitePatch] sitePatch (required):
  Future<Response> updateSiteWithHttpInfo(String ws, String site, String idempotencyKey, SitePatch sitePatch,) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/w/{ws}/sites/{site}'
      .replaceAll('{ws}', ws)
      .replaceAll('{site}', site);

    // ignore: prefer_final_locals
    Object? postBody = sitePatch;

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

  /// Change geofence radius and notes of a site
  ///
  /// Parameters:
  ///
  /// * [String] ws (required):
  ///
  /// * [String] site (required):
  ///
  /// * [String] idempotencyKey (required):
  ///   Client-generated key (e.g. a UUID); retries of one write reuse it.
  ///
  /// * [SitePatch] sitePatch (required):
  Future<Site?> updateSite(String ws, String site, String idempotencyKey, SitePatch sitePatch,) async {
    final response = await updateSiteWithHttpInfo(ws, site, idempotencyKey, sitePatch,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Site',) as Site;
    
    }
    return null;
  }
}
