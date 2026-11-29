# megajob_api.model.Node

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**parentId** | **String** | Absent at the top level. | [optional] 
**kind** | [**NodeKind**](NodeKind.md) |  | 
**title** | **String** |  | 
**position** | **int** | Index among siblings, from 0. | 
**status** | [**NodeStatus**](NodeStatus.md) |  | 
**plannedStart** | [**DateTime**](DateTime.md) |  | [optional] 
**plannedEnd** | [**DateTime**](DateTime.md) |  | [optional] 
**tradeTags** | **List<String>** |  | [default to const []]
**delegatedProviderId** | **String** | The crew whose lead manages everything below this node (B6). | [optional] 
**editable** | **bool** | Whether the caller may change or move this node. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


