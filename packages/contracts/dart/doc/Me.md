# megajob_api.model.Me

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**phone** | **String** | Empty for a user who signs in by e-mail only. | 
**email** | **String** | Missing for a user who signs in by phone only. | [optional] 
**name** | **String** |  | 
**locale** | [**Locale**](Locale.md) |  | 
**roles** | **List<String>** | Global roles. | [default to const []]
**workspaces** | [**List<WorkspaceRole>**](WorkspaceRole.md) |  | [default to const []]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


