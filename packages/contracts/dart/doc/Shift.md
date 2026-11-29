# megajob_api.model.Shift

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**projectId** | **String** |  | 
**nodeId** | **String** |  | [optional] 
**nodeTitle** | **String** |  | [optional] 
**providerId** | **String** |  | 
**memberId** | **String** |  | 
**memberName** | **String** |  | 
**plannedDate** | [**DateTime**](DateTime.md) |  | 
**windowStart** | **String** |  | 
**windowEnd** | **String** |  | 
**kind** | [**ShiftKind**](ShiftKind.md) |  | 
**taskSummary** | **String** |  | 
**tasks** | **List<String>** |  | [default to const []]
**status** | [**ShiftStatus**](ShiftStatus.md) |  | 
**firmAt** | [**DateTime**](DateTime.md) |  | [optional] 
**releaseReason** | **String** |  | [optional] 
**createdAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


