# megajob_api.model.CraftShift

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**workspaceId** | **String** |  | 
**workspaceName** | **String** |  | 
**projectTitle** | **String** |  | 
**nodeTitle** | **String** |  | [optional] 
**addressText** | **String** |  | [optional] 
**accessNote** | **String** |  | [optional] 
**plannedDate** | [**DateTime**](DateTime.md) |  | 
**windowStart** | **String** |  | 
**windowEnd** | **String** |  | 
**kind** | [**ShiftKind**](ShiftKind.md) |  | 
**taskSummary** | **String** |  | 
**tasks** | **List<String>** |  | [default to const []]
**status** | [**ShiftStatus**](ShiftStatus.md) |  | 
**freezeAt** | [**DateTime**](DateTime.md) | From then on a held shift is firm. | 
**firmAt** | [**DateTime**](DateTime.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


