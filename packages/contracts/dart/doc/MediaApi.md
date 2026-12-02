# megajob_api.api.MediaApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**exportProjectPdf**](MediaApi.md#exportprojectpdf) | **GET** /v1/w/{ws}/projects/{project}/export.pdf | The job's diary as PDF (A11)
[**getMediaContent**](MediaApi.md#getmediacontent) | **GET** /v1/w/{ws}/media/{media}/content | The photo itself
[**getVoiceContent**](MediaApi.md#getvoicecontent) | **GET** /v1/w/{ws}/voice/{voice}/content | The recording itself
[**listDiary**](MediaApi.md#listdiary) | **GET** /v1/w/{ws}/projects/{project}/diary | Diary entries of a job, one per shift
[**listProjectMedia**](MediaApi.md#listprojectmedia) | **GET** /v1/w/{ws}/projects/{project}/media | Photos of a job, with matches to other jobs (A6)


# **exportProjectPdf**
> MultipartFile exportProjectPdf(ws, project, lang)

The job's diary as PDF (A11)

Every day, verified times, photos, diary entries and transcripts.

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
final lang = ; // Locale | Language of the document (cs, uk, en); default cs.

try {
    final result = api_instance.exportProjectPdf(ws, project, lang);
    print(result);
} catch (e) {
    print('Exception when calling MediaApi->exportProjectPdf: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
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

# **getVoiceContent**
> MultipartFile getVoiceContent(ws, voice)

The recording itself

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
final voice = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.getVoiceContent(ws, voice);
    print(result);
} catch (e) {
    print('Exception when calling MediaApi->getVoiceContent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **voice** | **String**|  | 

### Return type

[**MultipartFile**](MultipartFile.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: audio/mp4, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDiary**
> List<DiaryEntry> listDiary(ws, project)

Diary entries of a job, one per shift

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
    final result = api_instance.listDiary(ws, project);
    print(result);
} catch (e) {
    print('Exception when calling MediaApi->listDiary: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 

### Return type

[**List<DiaryEntry>**](DiaryEntry.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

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

