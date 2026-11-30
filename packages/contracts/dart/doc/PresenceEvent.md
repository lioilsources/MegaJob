# megajob_api.model.PresenceEvent

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**shiftId** | **String** |  | 
**kind** | [**PresenceKind**](PresenceKind.md) |  | 
**capturedAt** | [**DateTime**](DateTime.md) |  | 
**receivedAt** | [**DateTime**](DateTime.md) |  | 
**withinGeofence** | **bool** |  | [optional] 
**distanceBucket** | [**DistanceBucket**](DistanceBucket.md) |  | [optional] 
**accuracyM** | **int** |  | [optional] 
**lateSync** | **bool** |  | 
**mockLocation** | **bool** |  | 
**attestationOk** | **bool** |  | [optional] 
**shiftStatus** | [**ShiftStatus**](ShiftStatus.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


