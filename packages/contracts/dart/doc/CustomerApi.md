# megajob_api.api.CustomerApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**exportMyProjectPdf**](CustomerApi.md#exportmyprojectpdf) | **GET** /v1/projects/{project}/export.pdf | The diary of a followed job as PDF (A11)
[**getMyOutline**](CustomerApi.md#getmyoutline) | **GET** /v1/projects/{project}/outline | Outline of a job the caller follows as a customer contact (C4)
[**getMyProject**](CustomerApi.md#getmyproject) | **GET** /v1/projects/{project} | One job the caller follows as a customer contact
[**getMyProjectPhoto**](CustomerApi.md#getmyprojectphoto) | **GET** /v1/projects/{project}/media/{media}/content | A photo of the job for its customer contact
[**listMyProjectShifts**](CustomerApi.md#listmyprojectshifts) | **GET** /v1/projects/{project}/shifts | The job's days for its customer contact (today and the diary)
[**listMyProjects**](CustomerApi.md#listmyprojects) | **GET** /v1/projects | Jobs the caller follows as a customer contact


# **exportMyProjectPdf**
> MultipartFile exportMyProjectPdf(project, lang)

The diary of a followed job as PDF (A11)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final lang = ; // Locale | Language of the document (cs, uk, en); default cs.

try {
    final result = api_instance.exportMyProjectPdf(project, lang);
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->exportMyProjectPdf: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **project** | **String**|  | 
 **lang** | [**Locale**](.md)| Language of the document (cs, uk, en); default cs. | [optional] 

### Return type

[**MultipartFile**](MultipartFile.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/pdf, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyOutline**
> List<OutlineNode> getMyOutline(project)

Outline of a job the caller follows as a customer contact (C4)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyOutline(project);
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->getMyOutline: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **project** | **String**|  | 

### Return type

[**List<OutlineNode>**](OutlineNode.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyProject**
> CustomerProject getMyProject(project)

One job the caller follows as a customer contact

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyProject(project);
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->getMyProject: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **project** | **String**|  | 

### Return type

[**CustomerProject**](CustomerProject.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMyProjectPhoto**
> MultipartFile getMyProjectPhoto(project, media)

A photo of the job for its customer contact

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final media = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getMyProjectPhoto(project, media);
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->getMyProjectPhoto: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **project** | **String**|  | 
 **media** | **String**|  | 

### Return type

[**MultipartFile**](MultipartFile.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/jpeg, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyProjectShifts**
> List<CustomerShift> listMyProjectShifts(project, from, to)

The job's days for its customer contact (today and the diary)

Who works when, arrival and departure times, the diary entry, photos and transcripts. Never a place (A8). Default range: 30 days back to 7 days ahead. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final from = 2013-10-20; // DateTime | 
final to = 2013-10-20; // DateTime | 

try {
    final result = api_instance.listMyProjectShifts(project, from, to);
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->listMyProjectShifts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **project** | **String**|  | 
 **from** | **DateTime**|  | [optional] 
 **to** | **DateTime**|  | [optional] 

### Return type

[**List<CustomerShift>**](CustomerShift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyProjects**
> List<CustomerProject> listMyProjects()

Jobs the caller follows as a customer contact

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CustomerApi();

try {
    final result = api_instance.listMyProjects();
    print(result);
} catch (e) {
    print('Exception when calling CustomerApi->listMyProjects: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List<CustomerProject>**](CustomerProject.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

