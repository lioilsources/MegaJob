//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InviteAccepted {
  /// Returns a new [InviteAccepted] instance.
  InviteAccepted({
    required this.kind,
    required this.workspaceId,
    required this.workspaceName,
    this.projectId,
  });

  InviteKind kind;

  String workspaceId;

  String workspaceName;

  /// The job a customer contact now follows.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? projectId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InviteAccepted &&
    other.kind == kind &&
    other.workspaceId == workspaceId &&
    other.workspaceName == workspaceName &&
    other.projectId == projectId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (workspaceId.hashCode) +
    (workspaceName.hashCode) +
    (projectId == null ? 0 : projectId!.hashCode);

  @override
  String toString() => 'InviteAccepted[kind=$kind, workspaceId=$workspaceId, workspaceName=$workspaceName, projectId=$projectId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'workspace_id'] = this.workspaceId;
      json[r'workspace_name'] = this.workspaceName;
    if (this.projectId != null) {
      json[r'project_id'] = this.projectId;
    } else {
      json[r'project_id'] = null;
    }
    return json;
  }

  /// Returns a new [InviteAccepted] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InviteAccepted? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InviteAccepted[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InviteAccepted[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InviteAccepted(
        kind: InviteKind.fromJson(json[r'kind'])!,
        workspaceId: mapValueOfType<String>(json, r'workspace_id')!,
        workspaceName: mapValueOfType<String>(json, r'workspace_name')!,
        projectId: mapValueOfType<String>(json, r'project_id'),
      );
    }
    return null;
  }

  static List<InviteAccepted> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InviteAccepted>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InviteAccepted.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InviteAccepted> mapFromJson(dynamic json) {
    final map = <String, InviteAccepted>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InviteAccepted.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InviteAccepted-objects as value to a dart map
  static Map<String, List<InviteAccepted>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InviteAccepted>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InviteAccepted.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'workspace_id',
    'workspace_name',
  };
}

