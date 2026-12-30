# megajob_api.model.NetworkEntry

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**providerId** | **String** |  | 
**name** | **String** | Name of the craftsman (lead of the crew) or the firm. | 
**phone** | **String** | Empty when the craftsman signs in by e-mail only. | 
**email** | **String** |  | [optional] 
**ico** | **String** |  | [optional] 
**status** | [**NetworkStatus**](NetworkStatus.md) |  | 
**privateNote** | **String** | Visible only inside this workspace (B1). | 
**privateRating** | **int** |  | [optional] 
**tradeTags** | **List<String>** |  | [default to const []]
**addedAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


