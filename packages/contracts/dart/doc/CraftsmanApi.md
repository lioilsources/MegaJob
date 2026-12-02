# megajob_api.api.CraftsmanApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptShift**](CraftsmanApi.md#acceptshift) | **POST** /v1/shifts/{shift}/accept | Take an offered shift (Beru)
[**declineShift**](CraftsmanApi.md#declineshift) | **POST** /v1/shifts/{shift}/decline | Decline an offered shift (Nemůžu)
[**getPrivacy**](CraftsmanApi.md#getprivacy) | **GET** /v1/me/privacy | What coordinators see of the caller's other work
[**listMyShifts**](CraftsmanApi.md#listmyshifts) | **GET** /v1/shifts | The caller's shifts across all workspaces (B2)
[**recordPresence**](CraftsmanApi.md#recordpresence) | **POST** /v1/shifts/{shift}/presence | Record an arrival, departure or check on site
[**releaseShift**](CraftsmanApi.md#releaseshift) | **POST** /v1/shifts/{shift}/release | Release a held or firm shift
[**updatePrivacy**](CraftsmanApi.md#updateprivacy) | **PATCH** /v1/me/privacy | Change what coordinators see of the caller's other work
[**uploadMedia**](CraftsmanApi.md#uploadmedia) | **POST** /v1/shifts/{shift}/media | Upload a photo taken with the app's camera during the shift


# **acceptShift**
> CraftShift acceptShift(shift, idempotencyKey)

Take an offered shift (Beru)

offered becomes held, or firm when the freeze time has passed (C2).

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.

try {
    final result = api_instance.acceptShift(shift, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->acceptShift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 

### Return type

[**CraftShift**](CraftShift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **declineShift**
> CraftShift declineShift(shift, idempotencyKey)

Decline an offered shift (Nemůžu)

Declining has no effect on the craftsman beyond the audit record (C1).

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.

try {
    final result = api_instance.declineShift(shift, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->declineShift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 

### Return type

[**CraftShift**](CraftShift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPrivacy**
> Privacy getPrivacy()

What coordinators see of the caller's other work

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();

try {
    final result = api_instance.getPrivacy();
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->getPrivacy: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Privacy**](Privacy.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyShifts**
> List<CraftShift> listMyShifts(from, to)

The caller's shifts across all workspaces (B2)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final from = 2013-10-20; // DateTime | First day; default today.
final to = 2013-10-20; // DateTime | Last day; default 14 days after from, at most 62.

try {
    final result = api_instance.listMyShifts(from, to);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->listMyShifts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **from** | **DateTime**| First day; default today. | [optional] 
 **to** | **DateTime**| Last day; default 14 days after from, at most 62. | [optional] 

### Return type

[**List<CraftShift>**](CraftShift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **recordPresence**
> PresenceEvent recordPresence(shift, idempotencyKey, presenceCapture)

Record an arrival, departure or check on site

Capture, then verify (plan 12, A1–A4). The server checks the site's radius and discards the coordinates: they are never stored, logged or returned. A capture sent late from the app's queue keeps its captured_at and is marked late_sync. Repeating an Idempotency-Key answers the stored event. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final presenceCapture = PresenceCapture(); // PresenceCapture | 

try {
    final result = api_instance.recordPresence(shift, idempotencyKey, presenceCapture);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->recordPresence: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **presenceCapture** | [**PresenceCapture**](PresenceCapture.md)|  | 

### Return type

[**PresenceEvent**](PresenceEvent.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **releaseShift**
> CraftShift releaseShift(shift, idempotencyKey, shiftRelease)

Release a held or firm shift

Released from held with one tap; from firm a reason is required. Coordinators are notified (C3).

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final shiftRelease = ShiftRelease(); // ShiftRelease | 

try {
    final result = api_instance.releaseShift(shift, idempotencyKey, shiftRelease);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->releaseShift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **shiftRelease** | [**ShiftRelease**](ShiftRelease.md)|  | [optional] 

### Return type

[**CraftShift**](CraftShift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updatePrivacy**
> Privacy updatePrivacy(idempotencyKey, privacyPatch)

Change what coordinators see of the caller's other work

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final privacyPatch = PrivacyPatch(); // PrivacyPatch | 

try {
    final result = api_instance.updatePrivacy(idempotencyKey, privacyPatch);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->updatePrivacy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **privacyPatch** | [**PrivacyPatch**](PrivacyPatch.md)|  | 

### Return type

[**Privacy**](Privacy.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **uploadMedia**
> Media uploadMedia(shift, idempotencyKey, file, kind, capturedAt)

Upload a photo taken with the app's camera during the shift

Media come only from the app's camera (hard rule 3, A5): the photo must be captured on the shift's day by the craftsman on the shift. The server computes sha256 and a perceptual hash and marks a match with a photo of another shift (A6). Repeating an Idempotency-Key answers the stored media. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = CraftsmanApi();
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final file = BINARY_DATA_HERE; // MultipartFile | JPEG from the app's camera, at most 12 MB.
final kind = ; // MediaKind | 
final capturedAt = 2013-10-20T19:20:30+01:00; // DateTime | 

try {
    final result = api_instance.uploadMedia(shift, idempotencyKey, file, kind, capturedAt);
    print(result);
} catch (e) {
    print('Exception when calling CraftsmanApi->uploadMedia: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **file** | **MultipartFile**| JPEG from the app's camera, at most 12 MB. | 
 **kind** | [**MediaKind**](MediaKind.md)|  | 
 **capturedAt** | **DateTime**|  | 

### Return type

[**Media**](Media.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

