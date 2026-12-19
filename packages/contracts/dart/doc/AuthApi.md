# megajob_api.api.AuthApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getMe**](AuthApi.md#getme) | **GET** /v1/me | The signed-in user, global roles and workspace roles
[**requestOtp**](AuthApi.md#requestotp) | **POST** /v1/auth/otp/request | Send a one-time sign-in code by SMS
[**updateMe**](AuthApi.md#updateme) | **PATCH** /v1/me | Change the caller's own name
[**verifyOtp**](AuthApi.md#verifyotp) | **POST** /v1/auth/otp/verify | Exchange the code for a session


# **getMe**
> Me getMe()

The signed-in user, global roles and workspace roles

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();

try {
    final result = api_instance.getMe();
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->getMe: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Me**](Me.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **requestOtp**
> OtpRequested requestOtp(idempotencyKey, otpRequest)

Send a one-time sign-in code by SMS

Does not reveal whether the phone number has an account; the account is created on the first successful verification. A repeated request with the same Idempotency-Key returns the first answer and sends no second SMS. 

### Example
```dart
import 'package:megajob_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final otpRequest = OtpRequest(); // OtpRequest | 

try {
    final result = api_instance.requestOtp(idempotencyKey, otpRequest);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->requestOtp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **otpRequest** | [**OtpRequest**](OtpRequest.md)|  | 

### Return type

[**OtpRequested**](OtpRequested.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateMe**
> Me updateMe(idempotencyKey, mePatch)

Change the caller's own name

The name is what coordinators, crews and customers see instead of the phone number. A craftsman's own entry in the networks follows it (a crew named otherwise keeps its name). Audited as user.name; the audit holds no name. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = AuthApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final mePatch = MePatch(); // MePatch | 

try {
    final result = api_instance.updateMe(idempotencyKey, mePatch);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->updateMe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **mePatch** | [**MePatch**](MePatch.md)|  | 

### Return type

[**Me**](Me.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verifyOtp**
> Session verifyOtp(idempotencyKey, otpVerify)

Exchange the code for a session

A repeated request with the same Idempotency-Key (the first answer was lost) returns a fresh token for the same session; the earlier token stops working. 

### Example
```dart
import 'package:megajob_api/api.dart';

final api_instance = AuthApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final otpVerify = OtpVerify(); // OtpVerify | 

try {
    final result = api_instance.verifyOtp(idempotencyKey, otpVerify);
    print(result);
} catch (e) {
    print('Exception when calling AuthApi->verifyOtp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **otpVerify** | [**OtpVerify**](OtpVerify.md)|  | 

### Return type

[**Session**](Session.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

