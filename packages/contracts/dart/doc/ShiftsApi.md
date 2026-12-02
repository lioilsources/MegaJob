# megajob_api.api.ShiftsApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createShift**](ShiftsApi.md#createshift) | **POST** /v1/w/{ws}/projects/{project}/shifts | Offer a shift to a craftsman of the network (owner, coordinator)
[**getBoard**](ShiftsApi.md#getboard) | **GET** /v1/w/{ws}/board | Nástěnka — the workspace's shifts of one day and unread alerts (A10)
[**listShifts**](ShiftsApi.md#listshifts) | **GET** /v1/w/{ws}/projects/{project}/shifts | Shifts of a job by day and time
[**updateShift**](ShiftsApi.md#updateshift) | **PATCH** /v1/w/{ws}/projects/{project}/shifts/{shift} | Change, offer again or cancel a shift (owner, coordinator)


# **createShift**
> Shift createShift(ws, project, idempotencyKey, shiftCreate)

Offer a shift to a craftsman of the network (owner, coordinator)

A new shift is offered (C1). The craftsman accepts or declines; declining has no effect.

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ShiftsApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final shiftCreate = ShiftCreate(); // ShiftCreate | 

try {
    final result = api_instance.createShift(ws, project, idempotencyKey, shiftCreate);
    print(result);
} catch (e) {
    print('Exception when calling ShiftsApi->createShift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **shiftCreate** | [**ShiftCreate**](ShiftCreate.md)|  | 

### Return type

[**Shift**](Shift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBoard**
> Board getBoard(ws, day)

Nástěnka — the workspace's shifts of one day and unread alerts (A10)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ShiftsApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final day = 2013-10-20; // DateTime | Default today (Prague).

try {
    final result = api_instance.getBoard(ws, day);
    print(result);
} catch (e) {
    print('Exception when calling ShiftsApi->getBoard: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **day** | **DateTime**| Default today (Prague). | [optional] 

### Return type

[**Board**](Board.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listShifts**
> List<Shift> listShifts(ws, project)

Shifts of a job by day and time

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ShiftsApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listShifts(ws, project);
    print(result);
} catch (e) {
    print('Exception when calling ShiftsApi->listShifts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 

### Return type

[**List<Shift>**](Shift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateShift**
> Shift updateShift(ws, project, shift, idempotencyKey, shiftPatch)

Change, offer again or cancel a shift (owner, coordinator)

Date, time and craftsman change only while nobody holds the shift (offered, declined, released). Another craftsman for a declined or released shift offers it again. Cancelling needs a reason. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = ShiftsApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final project = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final shift = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final shiftPatch = ShiftPatch(); // ShiftPatch | 

try {
    final result = api_instance.updateShift(ws, project, shift, idempotencyKey, shiftPatch);
    print(result);
} catch (e) {
    print('Exception when calling ShiftsApi->updateShift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **project** | **String**|  | 
 **shift** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **shiftPatch** | [**ShiftPatch**](ShiftPatch.md)|  | 

### Return type

[**Shift**](Shift.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

