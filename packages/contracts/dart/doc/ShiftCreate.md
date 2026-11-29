# megajob_api.model.ShiftCreate

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**nodeId** | **String** | The outline node the shift works on. | [optional] 
**providerId** | **String** |  | 
**memberId** | **String** | Absent picks the crew's lead. | [optional] 
**plannedDate** | [**DateTime**](DateTime.md) |  | 
**windowStart** | **String** |  | 
**windowEnd** | **String** |  | 
**kind** | [**ShiftKind**](ShiftKind.md) |  | 
**taskSummary** | **String** |  | [optional] 
**tasks** | **List<String>** |  | [optional] [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


