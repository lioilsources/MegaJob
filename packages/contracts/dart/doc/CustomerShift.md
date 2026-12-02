# megajob_api.model.CustomerShift

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**plannedDate** | [**DateTime**](DateTime.md) |  | 
**windowStart** | **String** |  | 
**windowEnd** | **String** |  | 
**memberName** | **String** |  | 
**nodeTitle** | **String** |  | [optional] 
**status** | [**ShiftStatus**](ShiftStatus.md) |  | 
**checkInAt** | [**DateTime**](DateTime.md) |  | [optional] 
**checkInVerified** | **bool** |  | [optional] 
**checkOutAt** | [**DateTime**](DateTime.md) |  | [optional] 
**percentDone** | **int** |  | [optional] 
**note** | **String** |  | [optional] 
**tasksDone** | **List<String>** |  | [optional] [default to const []]
**diaryClosed** | **bool** |  | [optional] 
**photos** | [**List<CustomerPhoto>**](CustomerPhoto.md) |  | [default to const []]
**transcripts** | **List<String>** | Transcribed voice notes of the shift. | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


