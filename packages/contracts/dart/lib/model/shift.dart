//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Shift {
  /// Returns a new [Shift] instance.
  Shift({
    required this.id,
    required this.projectId,
    this.nodeId,
    this.nodeTitle,
    required this.providerId,
    required this.memberId,
    required this.memberName,
    required this.plannedDate,
    required this.windowStart,
    required this.windowEnd,
    required this.kind,
    required this.taskSummary,
    this.tasks = const [],
    required this.status,
    this.firmAt,
    this.releaseReason,
    this.checkInAt,
    this.checkInVerified,
    this.checkOutAt,
    required this.createdAt,
  });

  String id;

  String projectId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeTitle;

  String providerId;

  String memberId;

  String memberName;

  DateTime plannedDate;

  String windowStart;

  String windowEnd;

  ShiftKind kind;

  String taskSummary;

  List<String> tasks;

  ShiftStatus status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? firmAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? releaseReason;

  /// When the craftsman arrived (captured time of the first check-in).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? checkInAt;

  /// Whether that check-in was inside the site's radius (A2).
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

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Shift &&
    other.id == id &&
    other.projectId == projectId &&
    other.nodeId == nodeId &&
    other.nodeTitle == nodeTitle &&
    other.providerId == providerId &&
    other.memberId == memberId &&
    other.memberName == memberName &&
    other.plannedDate == plannedDate &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.kind == kind &&
    other.taskSummary == taskSummary &&
    _deepEquality.equals(other.tasks, tasks) &&
    other.status == status &&
    other.firmAt == firmAt &&
    other.releaseReason == releaseReason &&
    other.checkInAt == checkInAt &&
    other.checkInVerified == checkInVerified &&
    other.checkOutAt == checkOutAt &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (projectId.hashCode) +
    (nodeId == null ? 0 : nodeId!.hashCode) +
    (nodeTitle == null ? 0 : nodeTitle!.hashCode) +
    (providerId.hashCode) +
    (memberId.hashCode) +
    (memberName.hashCode) +
    (plannedDate.hashCode) +
    (windowStart.hashCode) +
    (windowEnd.hashCode) +
    (kind.hashCode) +
    (taskSummary.hashCode) +
    (tasks.hashCode) +
    (status.hashCode) +
    (firmAt == null ? 0 : firmAt!.hashCode) +
    (releaseReason == null ? 0 : releaseReason!.hashCode) +
    (checkInAt == null ? 0 : checkInAt!.hashCode) +
    (checkInVerified == null ? 0 : checkInVerified!.hashCode) +
    (checkOutAt == null ? 0 : checkOutAt!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'Shift[id=$id, projectId=$projectId, nodeId=$nodeId, nodeTitle=$nodeTitle, providerId=$providerId, memberId=$memberId, memberName=$memberName, plannedDate=$plannedDate, windowStart=$windowStart, windowEnd=$windowEnd, kind=$kind, taskSummary=$taskSummary, tasks=$tasks, status=$status, firmAt=$firmAt, releaseReason=$releaseReason, checkInAt=$checkInAt, checkInVerified=$checkInVerified, checkOutAt=$checkOutAt, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'project_id'] = this.projectId;
    if (this.nodeId != null) {
      json[r'node_id'] = this.nodeId;
    } else {
      json[r'node_id'] = null;
    }
    if (this.nodeTitle != null) {
      json[r'node_title'] = this.nodeTitle;
    } else {
      json[r'node_title'] = null;
    }
      json[r'provider_id'] = this.providerId;
      json[r'member_id'] = this.memberId;
      json[r'member_name'] = this.memberName;
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate.toUtc());
      json[r'window_start'] = this.windowStart;
      json[r'window_end'] = this.windowEnd;
      json[r'kind'] = this.kind;
      json[r'task_summary'] = this.taskSummary;
      json[r'tasks'] = this.tasks;
      json[r'status'] = this.status;
    if (this.firmAt != null) {
      json[r'firm_at'] = this.firmAt!.toUtc().toIso8601String();
    } else {
      json[r'firm_at'] = null;
    }
    if (this.releaseReason != null) {
      json[r'release_reason'] = this.releaseReason;
    } else {
      json[r'release_reason'] = null;
    }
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
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [Shift] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Shift? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Shift[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Shift[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Shift(
        id: mapValueOfType<String>(json, r'id')!,
        projectId: mapValueOfType<String>(json, r'project_id')!,
        nodeId: mapValueOfType<String>(json, r'node_id'),
        nodeTitle: mapValueOfType<String>(json, r'node_title'),
        providerId: mapValueOfType<String>(json, r'provider_id')!,
        memberId: mapValueOfType<String>(json, r'member_id')!,
        memberName: mapValueOfType<String>(json, r'member_name')!,
        plannedDate: mapDateTime(json, r'planned_date', r'')!,
        windowStart: mapValueOfType<String>(json, r'window_start')!,
        windowEnd: mapValueOfType<String>(json, r'window_end')!,
        kind: ShiftKind.fromJson(json[r'kind'])!,
        taskSummary: mapValueOfType<String>(json, r'task_summary')!,
        tasks: json[r'tasks'] is Iterable
            ? (json[r'tasks'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        status: ShiftStatus.fromJson(json[r'status'])!,
        firmAt: mapDateTime(json, r'firm_at', r''),
        releaseReason: mapValueOfType<String>(json, r'release_reason'),
        checkInAt: mapDateTime(json, r'check_in_at', r''),
        checkInVerified: mapValueOfType<bool>(json, r'check_in_verified'),
        checkOutAt: mapDateTime(json, r'check_out_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
      );
    }
    return null;
  }

  static List<Shift> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Shift>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Shift.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Shift> mapFromJson(dynamic json) {
    final map = <String, Shift>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Shift.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Shift-objects as value to a dart map
  static Map<String, List<Shift>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Shift>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Shift.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'project_id',
    'provider_id',
    'member_id',
    'member_name',
    'planned_date',
    'window_start',
    'window_end',
    'kind',
    'task_summary',
    'tasks',
    'status',
    'created_at',
  };
}

