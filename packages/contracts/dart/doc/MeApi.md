# megajob_api.api.MeApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**listNotifications**](MeApi.md#listnotifications) | **GET** /v1/me/notifications | The caller's latest notifications
[**markNotificationsRead**](MeApi.md#marknotificationsread) | **POST** /v1/me/notifications/read | Mark the caller's notifications up to a time as read


# **listNotifications**
> List<Notification> listNotifications()

The caller's latest notifications

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MeApi();

try {
    final result = api_instance.listNotifications();
    print(result);
} catch (e) {
    print('Exception when calling MeApi->listNotifications: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List<Notification>**](Notification.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markNotificationsRead**
> markNotificationsRead(idempotencyKey, markNotificationsReadRequest)

Mark the caller's notifications up to a time as read

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = MeApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final markNotificationsReadRequest = MarkNotificationsReadRequest(); // MarkNotificationsReadRequest | 

try {
    api_instance.markNotificationsRead(idempotencyKey, markNotificationsReadRequest);
} catch (e) {
    print('Exception when calling MeApi->markNotificationsRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **markNotificationsReadRequest** | [**MarkNotificationsReadRequest**](MarkNotificationsReadRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

