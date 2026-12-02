# megajob_api.model.AuditEvent

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**occurredAt** | [**DateTime**](DateTime.md) |  | 
**actorId** | **String** | Empty for automatic steps (the freeze, late arrival alerts). | [optional] 
**actorName** | **String** |  | [optional] 
**entity** | **String** |  | 
**entityId** | **String** |  | [optional] 
**action** | **String** |  | 
**diff** | [**Map<String, Object>**](Object.md) | What changed, with the reason where one was given. | [default to const {}]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


