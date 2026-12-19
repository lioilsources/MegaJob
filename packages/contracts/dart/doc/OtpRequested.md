# megajob_api.model.OtpRequested

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**phone** | **String** | The number in E.164 the code was sent to. | [optional] 
**email** | **String** | The normalized e-mail address, when the code was asked for by e-mail. | [optional] 
**expiresIn** | **int** | Seconds the code stays valid. | 
**resendAfter** | **int** | Seconds before another code can be requested. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


