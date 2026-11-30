//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class BoardShift {
  /// Returns a new [BoardShift] instance.
  BoardShift({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.windowStart,
    required this.windowEnd,
    required this.memberName,
    this.nodeTitle,
    required this.status,
    this.checkInAt,
    this.checkInVerified,
    this.checkOutAt,
    required this.late_,
    this.percentDone,
    required this.diaryClosed,
    required this.photosBefore,
    required this.photosAfter,
  });

  String id;

  String projectId;

  String projectTitle;

  String windowStart;

  String windowEnd;

  String memberName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeTitle;

  ShiftStatus status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? checkInAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? checkInVerified;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? checkOutAt;

  /// No check-in 20 minutes after the window started.
  bool late_;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? percentDone;

  bool diaryClosed;

  int photosBefore;

  int photosAfter;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BoardShift &&
    other.id == id &&
    other.projectId == projectId &&
    other.projectTitle == projectTitle &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.memberName == memberName &&
    other.nodeTitle == nodeTitle &&
    other.status == status &&
    other.checkInAt == checkInAt &&
    other.checkInVerified == checkInVerified &&
    other.checkOutAt == checkOutAt &&
    other.late_ == late_ &&
    other.percentDone == percentDone &&
    other.diaryClosed == diaryClosed &&
    other.photosBefore == photosBefore &&
    other.photosAfter == photosAfter;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (projectId.hashCode) +
    (projectTitle.hashCode) +
    (windowStart.hashCode) +
    (windowEnd.hashCode) +
    (memberName.hashCode) +
    (nodeTitle == null ? 0 : nodeTitle!.hashCode) +
    (status.hashCode) +
    (checkInAt == null ? 0 : checkInAt!.hashCode) +
    (checkInVerified == null ? 0 : checkInVerified!.hashCode) +
    (checkOutAt == null ? 0 : checkOutAt!.hashCode) +
    (late_.hashCode) +
    (percentDone == null ? 0 : percentDone!.hashCode) +
    (diaryClosed.hashCode) +
    (photosBefore.hashCode) +
    (photosAfter.hashCode);

  @override
  String toString() => 'BoardShift[id=$id, projectId=$projectId, projectTitle=$projectTitle, windowStart=$windowStart, windowEnd=$windowEnd, memberName=$memberName, nodeTitle=$nodeTitle, status=$status, checkInAt=$checkInAt, checkInVerified=$checkInVerified, checkOutAt=$checkOutAt, late_=$late_, percentDone=$percentDone, diaryClosed=$diaryClosed, photosBefore=$photosBefore, photosAfter=$photosAfter]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'project_id'] = this.projectId;
      json[r'project_title'] = this.projectTitle;
      json[r'window_start'] = this.windowStart;
      json[r'window_end'] = this.windowEnd;
      json[r'member_name'] = this.memberName;
    if (this.nodeTitle != null) {
      json[r'node_title'] = this.nodeTitle;
    } else {
      json[r'node_title'] = null;
    }
      json[r'status'] = this.status;
    if (this.checkInAt != null) {
      json[r'check_in_at'] = this.checkInAt!.toUtc().toIso8601String();
    } else {
      json[r'check_in_at'] = null;
    }
    if (this.checkInVerified != null) {
      json[r'check_in_verified'] = this.checkInVerified;
    } else {
      json[r'check_in_verified'] = null;
    }
    if (this.checkOutAt != null) {
      json[r'check_out_at'] = this.checkOutAt!.toUtc().toIso8601String();
    } else {
      json[r'check_out_at'] = null;
    }
      json[r'late'] = this.late_;
    if (this.percentDone != null) {
      json[r'percent_done'] = this.percentDone;
    } else {
      json[r'percent_done'] = null;
    }
      json[r'diary_closed'] = this.diaryClosed;
      json[r'photos_before'] = this.photosBefore;
      json[r'photos_after'] = this.photosAfter;
    return json;
  }

  /// Returns a new [BoardShift] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BoardShift? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "BoardShift[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "BoardShift[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return BoardShift(
        id: mapValueOfType<String>(json, r'id')!,
        projectId: mapValueOfType<String>(json, r'project_id')!,
        projectTitle: mapValueOfType<String>(json, r'project_title')!,
        windowStart: mapValueOfType<String>(json, r'window_start')!,
        windowEnd: mapValueOfType<String>(json, r'window_end')!,
        memberName: mapValueOfType<String>(json, r'member_name')!,
        nodeTitle: mapValueOfType<String>(json, r'node_title'),
        status: ShiftStatus.fromJson(json[r'status'])!,
        checkInAt: mapDateTime(json, r'check_in_at', r''),
        checkInVerified: mapValueOfType<bool>(json, r'check_in_verified'),
        checkOutAt: mapDateTime(json, r'check_out_at', r''),
        late_: mapValueOfType<bool>(json, r'late')!,
        percentDone: mapValueOfType<int>(json, r'percent_done'),
        diaryClosed: mapValueOfType<bool>(json, r'diary_closed')!,
        photosBefore: mapValueOfType<int>(json, r'photos_before')!,
        photosAfter: mapValueOfType<int>(json, r'photos_after')!,
      );
    }
    return null;
  }

  static List<BoardShift> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BoardShift>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BoardShift.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BoardShift> mapFromJson(dynamic json) {
    final map = <String, BoardShift>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BoardShift.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BoardShift-objects as value to a dart map
  static Map<String, List<BoardShift>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BoardShift>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BoardShift.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'project_id',
    'project_title',
    'window_start',
    'window_end',
    'member_name',
    'status',
    'late',
    'diary_closed',
    'photos_before',
    'photos_after',
  };
}

