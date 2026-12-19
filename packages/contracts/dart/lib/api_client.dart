//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ApiClient {
  ApiClient({this.basePath = 'http://localhost', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType,
  ) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = StreamedRequest(method, uri);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          // ignore: avoid_types_on_closure_parameters
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = MultipartRequest(method, uri);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      switch(method) {
        case 'POST': return await _client.post(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'PUT': return await _client.put(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'DELETE': return await _client.delete(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'PATCH': return await _client.patch(uri, headers: nullableHeaderParams, body: msgBody,);
        case 'HEAD': return await _client.head(uri, headers: nullableHeaderParams,);
        case 'GET': return await _client.get(uri, headers: nullableHeaderParams,);
      }
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }

    throw ApiException(
      HttpStatus.badRequest,
      'Invalid HTTP operation: $method $path',
    );
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    // ignore: deprecated_member_use_from_same_package
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'Address':
          return Address.fromJson(value);
        case 'AuditEvent':
          return AuditEvent.fromJson(value);
        case 'Board':
          return Board.fromJson(value);
        case 'BoardShift':
          return BoardShift.fromJson(value);
        case 'BusySlot':
          return BusySlot.fromJson(value);
        case 'ContactInvite':
          return ContactInvite.fromJson(value);
        case 'ContactNotify':
          return ContactNotify.fromJson(value);
        case 'ContactRole':
          return ContactRoleTypeTransformer().decode(value);
        case 'CraftShift':
          return CraftShift.fromJson(value);
        case 'CustomerPhoto':
          return CustomerPhoto.fromJson(value);
        case 'CustomerProject':
          return CustomerProject.fromJson(value);
        case 'CustomerShift':
          return CustomerShift.fromJson(value);
        case 'DiaryEntry':
          return DiaryEntry.fromJson(value);
        case 'DiaryWrite':
          return DiaryWrite.fromJson(value);
        case 'DistanceBucket':
          return DistanceBucketTypeTransformer().decode(value);
        case 'Health':
          return Health.fromJson(value);
        case 'Invite':
          return Invite.fromJson(value);
        case 'InviteAccepted':
          return InviteAccepted.fromJson(value);
        case 'InviteCreate':
          return InviteCreate.fromJson(value);
        case 'InviteKind':
          return InviteKindTypeTransformer().decode(value);
        case 'InviteLink':
          return InviteLink.fromJson(value);
        case 'InvitePreview':
          return InvitePreview.fromJson(value);
        case 'Locale':
          return LocaleTypeTransformer().decode(value);
        case 'MarkNotificationsReadRequest':
          return MarkNotificationsReadRequest.fromJson(value);
        case 'Me':
          return Me.fromJson(value);
        case 'MePatch':
          return MePatch.fromJson(value);
        case 'Media':
          return Media.fromJson(value);
        case 'MediaKind':
          return MediaKindTypeTransformer().decode(value);
        case 'MediaMatch':
          return MediaMatch.fromJson(value);
        case 'MediaMatchKind':
          return MediaMatchKindTypeTransformer().decode(value);
        case 'MemberRole':
          return MemberRoleTypeTransformer().decode(value);
        case 'NetworkEntry':
          return NetworkEntry.fromJson(value);
        case 'NetworkPatch':
          return NetworkPatch.fromJson(value);
        case 'NetworkStatus':
          return NetworkStatusTypeTransformer().decode(value);
        case 'Node':
          return Node.fromJson(value);
        case 'NodeCreate':
          return NodeCreate.fromJson(value);
        case 'NodeKind':
          return NodeKindTypeTransformer().decode(value);
        case 'NodeMove':
          return NodeMove.fromJson(value);
        case 'NodePatch':
          return NodePatch.fromJson(value);
        case 'NodeStatus':
          return NodeStatusTypeTransformer().decode(value);
        case 'Notification':
          return Notification.fromJson(value);
        case 'OtpRequest':
          return OtpRequest.fromJson(value);
        case 'OtpRequested':
          return OtpRequested.fromJson(value);
        case 'OtpVerify':
          return OtpVerify.fromJson(value);
        case 'OutlineNode':
          return OutlineNode.fromJson(value);
        case 'PresenceCapture':
          return PresenceCapture.fromJson(value);
        case 'PresenceEvent':
          return PresenceEvent.fromJson(value);
        case 'PresenceKind':
          return PresenceKindTypeTransformer().decode(value);
        case 'Privacy':
          return Privacy.fromJson(value);
        case 'PrivacyPatch':
          return PrivacyPatch.fromJson(value);
        case 'Problem':
          return Problem.fromJson(value);
        case 'Project':
          return Project.fromJson(value);
        case 'ProjectContact':
          return ProjectContact.fromJson(value);
        case 'ProjectCreate':
          return ProjectCreate.fromJson(value);
        case 'ProjectMedia':
          return ProjectMedia.fromJson(value);
        case 'ProjectPatch':
          return ProjectPatch.fromJson(value);
        case 'ProjectStatus':
          return ProjectStatusTypeTransformer().decode(value);
        case 'Session':
          return Session.fromJson(value);
        case 'Shift':
          return Shift.fromJson(value);
        case 'ShiftCreate':
          return ShiftCreate.fromJson(value);
        case 'ShiftKind':
          return ShiftKindTypeTransformer().decode(value);
        case 'ShiftPatch':
          return ShiftPatch.fromJson(value);
        case 'ShiftRelease':
          return ShiftRelease.fromJson(value);
        case 'ShiftStatus':
          return ShiftStatusTypeTransformer().decode(value);
        case 'Site':
          return Site.fromJson(value);
        case 'SiteCreate':
          return SiteCreate.fromJson(value);
        case 'SitePatch':
          return SitePatch.fromJson(value);
        case 'TradeTag':
          return TradeTag.fromJson(value);
        case 'TradeTagCreate':
          return TradeTagCreate.fromJson(value);
        case 'TranscriptStatus':
          return TranscriptStatusTypeTransformer().decode(value);
        case 'VoiceNote':
          return VoiceNote.fromJson(value);
        case 'WorkspaceCreate':
          return WorkspaceCreate.fromJson(value);
        case 'WorkspaceRole':
          return WorkspaceRole.fromJson(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);
