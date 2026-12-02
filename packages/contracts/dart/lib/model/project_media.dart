//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProjectMedia {
  /// Returns a new [ProjectMedia] instance.
  ProjectMedia({
    required this.id,
    required this.shiftId,
    required this.kind,
    required this.capturedAt,
    required this.receivedAt,
    required this.sha256,
    required this.phash,
    required this.lateSync,
    required this.memberName,
    this.match,
  });

  String id;

  String shiftId;

  MediaKind kind;

  DateTime capturedAt;

  DateTime receivedAt;

  String sha256;

  String phash;

  bool lateSync;

  String memberName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  MediaMatch? match;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProjectMedia &&
    other.id == id &&
    other.shiftId == shiftId &&
    other.kind == kind &&
    other.capturedAt == capturedAt &&
    other.receivedAt == receivedAt &&
    other.sha256 == sha256 &&
    other.phash == phash &&
    other.lateSync == lateSync &&
    other.memberName == memberName &&
    other.match == match;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (shiftId.hashCode) +
    (kind.hashCode) +
    (capturedAt.hashCode) +
    (receivedAt.hashCode) +
    (sha256.hashCode) +
    (phash.hashCode) +
    (lateSync.hashCode) +
    (memberName.hashCode) +
    (match == null ? 0 : match!.hashCode);

  @override
  String toString() => 'ProjectMedia[id=$id, shiftId=$shiftId, kind=$kind, capturedAt=$capturedAt, receivedAt=$receivedAt, sha256=$sha256, phash=$phash, lateSync=$lateSync, memberName=$memberName, match=$match]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'shift_id'] = this.shiftId;
      json[r'kind'] = this.kind;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
      json[r'received_at'] = this.receivedAt.toUtc().toIso8601String();
      json[r'sha256'] = this.sha256;
      json[r'phash'] = this.phash;
      json[r'late_sync'] = this.lateSync;
      json[r'member_name'] = this.memberName;
    if (this.match != null) {
      json[r'match'] = this.match;
    } else {
      json[r'match'] = null;
    }
    return json;
  }

  /// Returns a new [ProjectMedia] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProjectMedia? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProjectMedia[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ProjectMedia[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ProjectMedia(
        id: mapValueOfType<String>(json, r'id')!,
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
        kind: MediaKind.fromJson(json[r'kind'])!,
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        receivedAt: mapDateTime(json, r'received_at', r'')!,
        sha256: mapValueOfType<String>(json, r'sha256')!,
        phash: mapValueOfType<String>(json, r'phash')!,
        lateSync: mapValueOfType<bool>(json, r'late_sync')!,
        memberName: mapValueOfType<String>(json, r'member_name')!,
        match: MediaMatch.fromJson(json[r'match']),
      );
    }
    return null;
  }

  static List<ProjectMedia> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProjectMedia>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProjectMedia.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProjectMedia> mapFromJson(dynamic json) {
    final map = <String, ProjectMedia>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProjectMedia.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProjectMedia-objects as value to a dart map
  static Map<String, List<ProjectMedia>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProjectMedia>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProjectMedia.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'shift_id',
    'kind',
    'captured_at',
    'received_at',
    'sha256',
    'phash',
    'late_sync',
    'member_name',
  };
}

