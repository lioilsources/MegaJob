# megajob_api.api.MediaApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getMediaContent**](MediaApi.md#getmediacontent) | **GET** /v1/w/{ws}/media/{media}/content | The photo itself
[**listProjectMedia**](MediaApi.md#listprojectmedia) | **GET** /v1/w/{ws}/projects/{project}/media | Photos of a job, with matches to other jobs (A6)


# **getMediaContent**
> MultipartFile getMediaContent(ws, media)

The photo itself

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MediaApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final media = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMediaContent(ws, media);
    print(result);
} catch (e) {
    print('Exception when calling MediaApi->getMediaContent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **media** | **String**|  | 

### Return type

[**MultipartFile**](MultipartFile.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listProjectMedia**
> List<ProjectMedia> listProjectMedia(ws, project)

Photos of a job, with matches to other jobs (A6)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MediaApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listProjectMedia(ws, project);
    print(result);
} catch (e) {
    print('Exception when calling MediaApi->listProjectMedia: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 

### Return type

[**List<ProjectMedia>**](ProjectMedia.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

