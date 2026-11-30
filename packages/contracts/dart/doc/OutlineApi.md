# megajob_api.api.OutlineApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createNode**](OutlineApi.md#createnode) | **POST** /v1/w/{ws}/projects/{project}/nodes | Insert a node anywhere in the outline, also into a running job (B3)
[**deleteNode**](OutlineApi.md#deletenode) | **DELETE** /v1/w/{ws}/projects/{project}/nodes/{node} | Delete a node with everything below it
[**listNodes**](OutlineApi.md#listnodes) | **GET** /v1/w/{ws}/projects/{project}/nodes | Outline of a job as a flat list (members; a crew lead sees its delegated part)
[**moveNode**](OutlineApi.md#movenode) | **POST** /v1/w/{ws}/projects/{project}/nodes/{node}/move | Move a node under another parent or to another position
[**updateNode**](OutlineApi.md#updatenode) | **PATCH** /v1/w/{ws}/projects/{project}/nodes/{node} | Change a node; only owners and coordinators delegate


# **createNode**
> Node createNode(ws, project, idempotencyKey, nodeCreate)

Insert a node anywhere in the outline, also into a running job (B3)

A crew lead may insert only below a node delegated to its crew (B6).

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OutlineApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final nodeCreate = NodeCreate(); // NodeCreate | 

try {
    final result = api_instance.createNode(ws, project, idempotencyKey, nodeCreate);
    print(result);
} catch (e) {
    print('Exception when calling OutlineApi->createNode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **nodeCreate** | [**NodeCreate**](NodeCreate.md)|  | 

### Return type

[**Node**](Node.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteNode**
> deleteNode(ws, project, node, idempotencyKey)

Delete a node with everything below it

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OutlineApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final node = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.

try {
    api_instance.deleteNode(ws, project, node, idempotencyKey);
} catch (e) {
    print('Exception when calling OutlineApi->deleteNode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **node** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listNodes**
> List<Node> listNodes(ws, project)

Outline of a job as a flat list (members; a crew lead sees its delegated part)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OutlineApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listNodes(ws, project);
    print(result);
} catch (e) {
    print('Exception when calling OutlineApi->listNodes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 

### Return type

[**List<Node>**](Node.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moveNode**
> Node moveNode(ws, project, node, idempotencyKey, nodeMove)

Move a node under another parent or to another position

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OutlineApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final node = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final nodeMove = NodeMove(); // NodeMove | 

try {
    final result = api_instance.moveNode(ws, project, node, idempotencyKey, nodeMove);
    print(result);
} catch (e) {
    print('Exception when calling OutlineApi->moveNode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **node** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **nodeMove** | [**NodeMove**](NodeMove.md)|  | 

### Return type

[**Node**](Node.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateNode**
> Node updateNode(ws, project, node, idempotencyKey, nodePatch)

Change a node; only owners and coordinators delegate

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = OutlineApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final node = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final nodePatch = NodePatch(); // NodePatch | 

try {
    final result = api_instance.updateNode(ws, project, node, idempotencyKey, nodePatch);
    print(result);
} catch (e) {
    print('Exception when calling OutlineApi->updateNode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **node** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **nodePatch** | [**NodePatch**](NodePatch.md)|  | 

### Return type

[**Node**](Node.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

