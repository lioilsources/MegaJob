//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library openapi.api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/auth_api.dart';
part 'api/craftsman_api.dart';
part 'api/customer_api.dart';
part 'api/me_api.dart';
part 'api/media_api.dart';
part 'api/network_api.dart';
part 'api/outline_api.dart';
part 'api/projects_api.dart';
part 'api/shifts_api.dart';
part 'api/system_api.dart';
part 'api/workspaces_api.dart';

part 'model/address.dart';
part 'model/audit_event.dart';
part 'model/board.dart';
part 'model/board_shift.dart';
part 'model/busy_slot.dart';
part 'model/contact_invite.dart';
part 'model/contact_notify.dart';
part 'model/contact_role.dart';
part 'model/craft_shift.dart';
part 'model/customer_photo.dart';
part 'model/customer_project.dart';
part 'model/customer_shift.dart';
part 'model/diary_entry.dart';
part 'model/diary_write.dart';
part 'model/distance_bucket.dart';
part 'model/health.dart';
part 'model/invite.dart';
part 'model/invite_accepted.dart';
part 'model/invite_create.dart';
part 'model/invite_kind.dart';
part 'model/invite_link.dart';
part 'model/invite_preview.dart';
part 'model/locale.dart';
part 'model/mark_notifications_read_request.dart';
part 'model/me.dart';
part 'model/me_patch.dart';
part 'model/media.dart';
part 'model/media_kind.dart';
part 'model/media_match.dart';
part 'model/media_match_kind.dart';
part 'model/member_role.dart';
part 'model/network_entry.dart';
part 'model/network_patch.dart';
part 'model/network_status.dart';
part 'model/node.dart';
part 'model/node_create.dart';
part 'model/node_kind.dart';
part 'model/node_move.dart';
part 'model/node_patch.dart';
part 'model/node_status.dart';
part 'model/notification.dart';
part 'model/otp_request.dart';
part 'model/otp_requested.dart';
part 'model/otp_verify.dart';
part 'model/outline_node.dart';
part 'model/presence_capture.dart';
part 'model/presence_event.dart';
part 'model/presence_kind.dart';
part 'model/privacy.dart';
part 'model/privacy_patch.dart';
part 'model/problem.dart';
part 'model/project.dart';
part 'model/project_contact.dart';
part 'model/project_create.dart';
part 'model/project_media.dart';
part 'model/project_patch.dart';
part 'model/project_status.dart';
part 'model/session.dart';
part 'model/shift.dart';
part 'model/shift_create.dart';
part 'model/shift_kind.dart';
part 'model/shift_patch.dart';
part 'model/shift_release.dart';
part 'model/shift_status.dart';
part 'model/site.dart';
part 'model/site_create.dart';
part 'model/site_patch.dart';
part 'model/trade_tag.dart';
part 'model/trade_tag_create.dart';
part 'model/transcript_status.dart';
part 'model/voice_note.dart';
part 'model/workspace_create.dart';
part 'model/workspace_role.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
