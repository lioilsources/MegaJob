# megajob_api.model.PresenceCapture

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | [**PresenceKind**](PresenceKind.md) |  | 
**lat** | **double** |  | [optional] 
**lon** | **double** |  | [optional] 
**accuracyM** | **int** |  | [optional] 
**capturedAt** | [**DateTime**](DateTime.md) |  | 
**mockLocation** | **bool** | The device reported a simulated position. | [optional] 
**attestation** | **String** | Device integrity token; not checked yet (attestation_ok stays empty). | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


