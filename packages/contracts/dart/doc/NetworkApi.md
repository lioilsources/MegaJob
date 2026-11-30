# megajob_api.api.NetworkApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createSite**](NetworkApi.md#createsite) | **POST** /v1/w/{ws}/sites | Add a site from a RÚIAN address or a map point
[**createTradeTag**](NetworkApi.md#createtradetag) | **POST** /v1/trade-tags | Add a trade to a workspace and use it at once (B4)
[**listNetwork**](NetworkApi.md#listnetwork) | **GET** /v1/w/{ws}/providers | Craftsmen in the workspace's network (added by invitation)
[**listProviderBusy**](NetworkApi.md#listproviderbusy) | **GET** /v1/w/{ws}/providers/{provider}/busy | When a craftsman of the network is busy elsewhere, only as time (B2)
[**listSites**](NetworkApi.md#listsites) | **GET** /v1/w/{ws}/sites | Sites of the workspace
[**listTradeTags**](NetworkApi.md#listtradetags) | **GET** /v1/trade-tags | Trades, global ones and those of my workspaces
[**searchAddresses**](NetworkApi.md#searchaddresses) | **GET** /v1/addresses | Search RÚIAN addresses
[**updateNetworkEntry**](NetworkApi.md#updatenetworkentry) | **PATCH** /v1/w/{ws}/providers/{provider} | Change the workspace's private view of a craftsman
[**updateSite**](NetworkApi.md#updatesite) | **PATCH** /v1/w/{ws}/sites/{site} | Change geofence radius and notes of a site


# **createSite**
> Site createSite(ws, idempotencyKey, siteCreate)

Add a site from a RÚIAN address or a map point

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final siteCreate = SiteCreate(); // SiteCreate | 

try {
    final result = api_instance.createSite(ws, idempotencyKey, siteCreate);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->createSite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **siteCreate** | [**SiteCreate**](SiteCreate.md)|  | 

### Return type

[**Site**](Site.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createTradeTag**
> TradeTag createTradeTag(idempotencyKey, tradeTagCreate)

Add a trade to a workspace and use it at once (B4)

A label that matches an existing visible trade or synonym returns that trade.

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final tradeTagCreate = TradeTagCreate(); // TradeTagCreate | 

try {
    final result = api_instance.createTradeTag(idempotencyKey, tradeTagCreate);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->createTradeTag: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **tradeTagCreate** | [**TradeTagCreate**](TradeTagCreate.md)|  | 

### Return type

[**TradeTag**](TradeTag.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listNetwork**
> List<NetworkEntry> listNetwork(ws)

Craftsmen in the workspace's network (added by invitation)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listNetwork(ws);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->listNetwork: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 

### Return type

[**List<NetworkEntry>**](NetworkEntry.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listProviderBusy**
> List<BusySlot> listProviderBusy(ws, provider, from, to)

When a craftsman of the network is busy elsewhere, only as time (B2)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final provider = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final from = 2013-10-20; // DateTime | 
final to = 2013-10-20; // DateTime | 

try {
    final result = api_instance.listProviderBusy(ws, provider, from, to);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->listProviderBusy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **provider** | **String**|  | 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**List<BusySlot>**](BusySlot.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listSites**
> List<Site> listSites(ws)

Sites of the workspace

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listSites(ws);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->listSites: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 

### Return type

[**List<Site>**](Site.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listTradeTags**
> List<TradeTag> listTradeTags()

Trades, global ones and those of my workspaces

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();

try {
    final result = api_instance.listTradeTags();
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->listTradeTags: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List<TradeTag>**](TradeTag.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchAddresses**
> List<Address> searchAddresses(q)

Search RÚIAN addresses

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final q = q_example; // String | 

try {
    final result = api_instance.searchAddresses(q);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->searchAddresses: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | 

### Return type

[**List<Address>**](Address.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateNetworkEntry**
> NetworkEntry updateNetworkEntry(ws, provider, idempotencyKey, networkPatch)

Change the workspace's private view of a craftsman

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final provider = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final networkPatch = NetworkPatch(); // NetworkPatch | 

try {
    final result = api_instance.updateNetworkEntry(ws, provider, idempotencyKey, networkPatch);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->updateNetworkEntry: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **provider** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **networkPatch** | [**NetworkPatch**](NetworkPatch.md)|  | 

### Return type

[**NetworkEntry**](NetworkEntry.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSite**
> Site updateSite(ws, site, idempotencyKey, sitePatch)

Change geofence radius and notes of a site

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = NetworkApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final site = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final sitePatch = SitePatch(); // SitePatch | 

try {
    final result = api_instance.updateSite(ws, site, idempotencyKey, sitePatch);
    print(result);
} catch (e) {
    print('Exception when calling NetworkApi->updateSite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **site** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **sitePatch** | [**SitePatch**](SitePatch.md)|  | 

### Return type

[**Site**](Site.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

