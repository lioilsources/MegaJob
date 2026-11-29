# megajob_api.model.NodePatch

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | [**NodeKind**](NodeKind.md) |  | [optional] 
**title** | **String** |  | [optional] 
**status** | [**NodeStatus**](NodeStatus.md) |  | [optional] 
**tradeTags** | **List<String>** |  | [optional] [default to const []]
**plannedStart** | [**DateTime**](DateTime.md) |  | [optional] 
**plannedEnd** | [**DateTime**](DateTime.md) |  | [optional] 
**clearDates** | **bool** |  | [optional] 
**delegatedProviderId** | **String** | Delegate the node to a crew of the workspace network (owner, coordinator). | [optional] 
**clearDelegation** | **bool** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


