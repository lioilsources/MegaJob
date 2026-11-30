# megajob_api.model.ShiftPatch

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**nodeId** | **String** |  | [optional] 
**clearNode** | **bool** |  | [optional] 
**providerId** | **String** |  | [optional] 
**memberId** | **String** |  | [optional] 
**plannedDate** | [**DateTime**](DateTime.md) |  | [optional] 
**windowStart** | **String** |  | [optional] 
**windowEnd** | **String** |  | [optional] 
**kind** | [**ShiftKind**](ShiftKind.md) |  | [optional] 
**taskSummary** | **String** |  | [optional] 
**tasks** | **List<String>** |  | [optional] [default to const []]
**cancel** | **bool** |  | [optional] 
**reason** | **String** | Required with cancel. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


