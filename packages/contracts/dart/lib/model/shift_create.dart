//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ShiftCreate {
  /// Returns a new [ShiftCreate] instance.
  ShiftCreate({
    this.nodeId,
    required this.providerId,
    this.memberId,
    required this.plannedDate,
    required this.windowStart,
    required this.windowEnd,
    required this.kind,
    this.taskSummary,
    this.tasks = const [],
  });

  /// The outline node the shift works on.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeId;

  String providerId;

  /// Absent picks the crew's lead.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? memberId;

  DateTime plannedDate;

  String windowStart;

  String windowEnd;

  ShiftKind kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? taskSummary;

  List<String> tasks;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShiftCreate &&
    other.nodeId == nodeId &&
    other.providerId == providerId &&
    other.memberId == memberId &&
    other.plannedDate == plannedDate &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.kind == kind &&
    other.taskSummary == taskSummary &&
    _deepEquality.equals(other.tasks, tasks);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (nodeId == null ? 0 : nodeId!.hashCode) +
    (providerId.hashCode) +
    (memberId == null ? 0 : memberId!.hashCode) +
    (plannedDate.hashCode) +
    (windowStart.hashCode) +
    (windowEnd.hashCode) +
    (kind.hashCode) +
    (taskSummary == null ? 0 : taskSummary!.hashCode) +
    (tasks.hashCode);

  @override
  String toString() => 'ShiftCreate[nodeId=$nodeId, providerId=$providerId, memberId=$memberId, plannedDate=$plannedDate, windowStart=$windowStart, windowEnd=$windowEnd, kind=$kind, taskSummary=$taskSummary, tasks=$tasks]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.nodeId != null) {
      json[r'node_id'] = this.nodeId;
    } else {
      json[r'node_id'] = null;
    }
      json[r'provider_id'] = this.providerId;
    if (this.memberId != null) {
      json[r'member_id'] = this.memberId;
    } else {
      json[r'member_id'] = null;
    }
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate.toUtc());
      json[r'window_start'] = this.windowStart;
      json[r'window_end'] = this.windowEnd;
      json[r'kind'] = this.kind;
    if (this.taskSummary != null) {
      json[r'task_summary'] = this.taskSummary;
    } else {
      json[r'task_summary'] = null;
    }
      json[r'tasks'] = this.tasks;
    return json;
  }

  /// Returns a new [ShiftCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShiftCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ShiftCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ShiftCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ShiftCreate(
        nodeId: mapValueOfType<String>(json, r'node_id'),
        providerId: mapValueOfType<String>(json, r'provider_id')!,
        memberId: mapValueOfType<String>(json, r'member_id'),
        plannedDate: mapDateTime(json, r'planned_date', r'')!,
        windowStart: mapValueOfType<String>(json, r'window_start')!,
        windowEnd: mapValueOfType<String>(json, r'window_end')!,
        kind: ShiftKind.fromJson(json[r'kind'])!,
        taskSummary: mapValueOfType<String>(json, r'task_summary'),
        tasks: json[r'tasks'] is Iterable
            ? (json[r'tasks'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ShiftCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShiftCreate> mapFromJson(dynamic json) {
    final map = <String, ShiftCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShiftCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShiftCreate-objects as value to a dart map
  static Map<String, List<ShiftCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShiftCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShiftCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'provider_id',
    'planned_date',
    'window_start',
    'window_end',
    'kind',
  };
}

