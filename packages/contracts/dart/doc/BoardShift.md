# megajob_api.model.BoardShift

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**projectId** | **String** |  | 
**projectTitle** | **String** |  | 
**windowStart** | **String** |  | 
**windowEnd** | **String** |  | 
**memberName** | **String** |  | 
**nodeTitle** | **String** |  | [optional] 
**status** | [**ShiftStatus**](ShiftStatus.md) |  | 
**checkInAt** | [**DateTime**](DateTime.md) |  | [optional] 
**checkInVerified** | **bool** |  | [optional] 
**checkOutAt** | [**DateTime**](DateTime.md) |  | [optional] 
**late_** | **bool** | No check-in 20 minutes after the window started. | 
**percentDone** | **int** |  | [optional] 
**diaryClosed** | **bool** |  | 
**photosBefore** | **int** |  | 
**photosAfter** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


