# megajob_api.model.Notification

## Load the model package
```dart
import 'package:megajob_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**type** | **String** | e.g. presence_check_in, presence_check_out, day_summary, media_match. | 
**payload** | [**Map<String, Object>**](Object.md) | Times, names and counts; never a place. | [default to const {}]
**createdAt** | [**DateTime**](DateTime.md) |  | 
**readAt** | [**DateTime**](DateTime.md) |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


