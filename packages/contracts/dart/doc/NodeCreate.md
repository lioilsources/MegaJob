# megajob_api.model.NodeCreate

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**parentId** | **String** | Absent for the top level. | [optional] 
**kind** | [**NodeKind**](NodeKind.md) |  | 
**title** | **String** |  | 
**position** | **int** | Index among siblings; later siblings move one down. Absent appends. | [optional] 
**tradeTags** | **List<String>** |  | [optional] [default to const []]
**plannedStart** | [**DateTime**](DateTime.md) |  | [optional] 
**plannedEnd** | [**DateTime**](DateTime.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


