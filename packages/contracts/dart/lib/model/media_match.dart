//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MediaMatch {
  /// Returns a new [MediaMatch] instance.
  MediaMatch({
    required this.kind,
    required this.sameWorkspace,
    this.projectId,
    this.projectTitle,
    this.capturedAt,
  });

  MediaMatchKind kind;

  bool sameWorkspace;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? projectId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? projectTitle;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? capturedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MediaMatch &&
    other.kind == kind &&
    other.sameWorkspace == sameWorkspace &&
    other.projectId == projectId &&
    other.projectTitle == projectTitle &&
    other.capturedAt == capturedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (sameWorkspace.hashCode) +
    (projectId == null ? 0 : projectId!.hashCode) +
    (projectTitle == null ? 0 : projectTitle!.hashCode) +
    (capturedAt == null ? 0 : capturedAt!.hashCode);

  @override
  String toString() => 'MediaMatch[kind=$kind, sameWorkspace=$sameWorkspace, projectId=$projectId, projectTitle=$projectTitle, capturedAt=$capturedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
      json[r'same_workspace'] = this.sameWorkspace;
    if (this.projectId != null) {
      json[r'project_id'] = this.projectId;
    } else {
      json[r'project_id'] = null;
    }
    if (this.projectTitle != null) {
      json[r'project_title'] = this.projectTitle;
    } else {
      json[r'project_title'] = null;
    }
    if (this.capturedAt != null) {
      json[r'captured_at'] = this.capturedAt!.toUtc().toIso8601String();
    } else {
      json[r'captured_at'] = null;
    }
    return json;
  }

  /// Returns a new [MediaMatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MediaMatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "MediaMatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "MediaMatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return MediaMatch(
        kind: MediaMatchKind.fromJson(json[r'kind'])!,
        sameWorkspace: mapValueOfType<bool>(json, r'same_workspace')!,
        projectId: mapValueOfType<String>(json, r'project_id'),
        projectTitle: mapValueOfType<String>(json, r'project_title'),
        capturedAt: mapDateTime(json, r'captured_at', r''),
      );
    }
    return null;
  }

  static List<MediaMatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaMatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaMatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MediaMatch> mapFromJson(dynamic json) {
    final map = <String, MediaMatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MediaMatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MediaMatch-objects as value to a dart map
  static Map<String, List<MediaMatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MediaMatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MediaMatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'same_workspace',
  };
}

