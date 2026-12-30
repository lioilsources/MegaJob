# megajob_api.model.InviteCreate

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**kind** | [**InviteKind**](InviteKind.md) |  | 
**phone** | **String** |  | [optional] 
**email** | **String** | The link is sent there; the person signs in with this address to accept. | [optional] 
**name** | **String** | Name of the invited person. On accepting it becomes the person's name unless they already have one; they can change it (PATCH /v1/me).  | [optional] 
**memberRole** | [**MemberRole**](MemberRole.md) |  | [optional] 
**projectId** | **String** | Required for kind customer. | [optional] 
**contactRole** | [**ContactRole**](ContactRole.md) |  | [optional] 
**locale** | [**Locale**](Locale.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


