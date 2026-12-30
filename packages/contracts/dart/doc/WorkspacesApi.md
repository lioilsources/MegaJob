# megajob_api.api.WorkspacesApi

## Load the API package
```dart
import 'package:megajob_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptInvite**](WorkspacesApi.md#acceptinvite) | **POST** /v1/invites/{token}/accept | Accept an invitation with the invited phone number
[**createInvite**](WorkspacesApi.md#createinvite) | **POST** /v1/w/{ws}/invites | Invite a craftsman or a colleague by a link sent to their e-mail or phone (owner, coordinator)
[**createWorkspace**](WorkspacesApi.md#createworkspace) | **POST** /v1/workspaces | Create a workspace; the caller becomes its owner
[**exportWorkspace**](WorkspacesApi.md#exportworkspace) | **GET** /v1/w/{ws}/export | All data of the workspace in one ZIP (B7)
[**getInvite**](WorkspacesApi.md#getinvite) | **GET** /v1/invites/{token} | What the SMS link invites to (no sign-in needed)
[**issueInviteLink**](WorkspacesApi.md#issueinvitelink) | **POST** /v1/w/{ws}/invites/{invite}/link | A fresh link of an open invitation, to hand over without SMS (owner, coordinator)
[**listAudit**](WorkspacesApi.md#listaudit) | **GET** /v1/w/{ws}/audit | Who changed what and why, newest first (A12)
[**listInvites**](WorkspacesApi.md#listinvites) | **GET** /v1/w/{ws}/invites | Invitations of a workspace (owner, coordinator)
[**listWorkspaces**](WorkspacesApi.md#listworkspaces) | **GET** /v1/workspaces | Workspaces of the caller with the caller's role


# **acceptInvite**
> InviteAccepted acceptInvite(token, idempotencyKey)

Accept an invitation with the invited phone number

Accepting twice answers the same. No IČO is needed (B5).

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final token = token_example; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.

try {
    final result = api_instance.acceptInvite(token, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->acceptInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 

### Return type

[**InviteAccepted**](InviteAccepted.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createInvite**
> Invite createInvite(ws, idempotencyKey, inviteCreate)

Invite a craftsman or a colleague by a link sent to their e-mail or phone (owner, coordinator)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final inviteCreate = InviteCreate(); // InviteCreate | 

try {
    final result = api_instance.createInvite(ws, idempotencyKey, inviteCreate);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->createInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **inviteCreate** | [**InviteCreate**](InviteCreate.md)|  | 

### Return type

[**Invite**](Invite.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createWorkspace**
> WorkspaceRole createWorkspace(idempotencyKey, workspaceCreate)

Create a workspace; the caller becomes its owner

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.
final workspaceCreate = WorkspaceCreate(); // WorkspaceCreate | 

try {
    final result = api_instance.createWorkspace(idempotencyKey, workspaceCreate);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->createWorkspace: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 
 **workspaceCreate** | [**WorkspaceCreate**](WorkspaceCreate.md)|  | 

### Return type

[**WorkspaceRole**](WorkspaceRole.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportWorkspace**
> MultipartFile exportWorkspace(ws)

All data of the workspace in one ZIP (B7)

JSON of every table of the workspace (jobs, sites, contacts, outline, shifts, presence, diary, media, voice notes, audit) and the photos and recordings themselves. Owners only. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.exportWorkspace(ws);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->exportWorkspace: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 

### Return type

[**MultipartFile**](MultipartFile.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/zip, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getInvite**
> InvitePreview getInvite(token)

What the SMS link invites to (no sign-in needed)

### Example
```dart
import 'package:megajob_api/api.dart';

final api_instance = WorkspacesApi();
final token = token_example; // String | 

try {
    final result = api_instance.getInvite(token);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->getInvite: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**|  | 

### Return type

[**InvitePreview**](InvitePreview.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **issueInviteLink**
> InviteLink issueInviteLink(ws, invite, idempotencyKey)

A fresh link of an open invitation, to hand over without SMS (owner, coordinator)

Only the hash of a link is stored, so a link cannot be shown again: every call replaces it and the links issued before, the one sent by SMS too, stop working. The answer is shown once and stored nowhere; a retry with the same Idempotency-Key issues one more link. Audited as invite.link with its author. 

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final invite = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final idempotencyKey = idempotencyKey_example; // String | Client-generated key (e.g. a UUID); retries of one write reuse it.

try {
    final result = api_instance.issueInviteLink(ws, invite, idempotencyKey);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->issueInviteLink: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **invite** | **String**|  | 
 **idempotencyKey** | **String**| Client-generated key (e.g. a UUID); retries of one write reuse it. | 

### Return type

[**InviteLink**](InviteLink.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAudit**
> List<AuditEvent> listAudit(ws, entityId, before)

Who changed what and why, newest first (A12)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 
final entityId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Only the events of one shift, job or other entity.
final before = 2013-10-20T19:20:30+01:00; // DateTime | Events older than this time (paging).

try {
    final result = api_instance.listAudit(ws, entityId, before);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->listAudit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 
 **entityId** | **String**| Only the events of one shift, job or other entity. | [optional] 
 **before** | **DateTime**| Events older than this time (paging). | [optional] 

### Return type

[**List<AuditEvent>**](AuditEvent.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listInvites**
> List<Invite> listInvites(ws)

Invitations of a workspace (owner, coordinator)

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();
final ws = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    final result = api_instance.listInvites(ws);
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->listInvites: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ws** | **String**|  | 

### Return type

[**List<Invite>**](Invite.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listWorkspaces**
> List<WorkspaceRole> listWorkspaces()

Workspaces of the caller with the caller's role

### Example
```dart
import 'package:megajob_api/api.dart';
// TODO Configure HTTP Bearer authorization: bearer
// Case 1. Use String Token
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken('YOUR_ACCESS_TOKEN');
// Case 2. Use Function which generate token.
// String yourTokenGeneratorFunction() { ... }
//defaultApiClient.getAuthentication<HttpBearerAuth>('bearer').setAccessToken(yourTokenGeneratorFunction);

final api_instance = WorkspacesApi();

try {
    final result = api_instance.listWorkspaces();
    print(result);
} catch (e) {
    print('Exception when calling WorkspacesApi->listWorkspaces: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List<WorkspaceRole>**](WorkspaceRole.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

