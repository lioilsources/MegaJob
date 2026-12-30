# megajob_api.model.Invite

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**kind** | [**InviteKind**](InviteKind.md) |  | 
**memberRole** | [**MemberRole**](MemberRole.md) |  | [optional] 
**phone** | **String** | Empty for an invitation by e-mail. | 
**email** | **String** | Set for an invitation by e-mail. | [optional] 
**name** | **String** | Name the coordinator gave the invited person; missing when none. | [optional] 
**projectId** | **String** |  | [optional] 
**contactRole** | [**ContactRole**](ContactRole.md) |  | [optional] 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**expiresAt** | [**DateTime**](DateTime.md) |  | 
**acceptedAt** | [**DateTime**](DateTime.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


