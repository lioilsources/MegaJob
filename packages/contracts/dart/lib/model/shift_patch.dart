//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ShiftPatch {
  /// Returns a new [ShiftPatch] instance.
  ShiftPatch({
    this.nodeId,
    this.clearNode,
    this.providerId,
    this.memberId,
    this.plannedDate,
    this.windowStart,
    this.windowEnd,
    this.kind,
    this.taskSummary,
    this.tasks = const [],
    this.cancel,
    this.reason,
  });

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
  bool? clearNode;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? providerId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? memberId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? plannedDate;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? windowStart;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? windowEnd;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ShiftKind? kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? taskSummary;

  List<String> tasks;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? cancel;

  /// Required with cancel.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShiftPatch &&
    other.nodeId == nodeId &&
    other.clearNode == clearNode &&
    other.providerId == providerId &&
    other.memberId == memberId &&
    other.plannedDate == plannedDate &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.kind == kind &&
    other.taskSummary == taskSummary &&
    _deepEquality.equals(other.tasks, tasks) &&
    other.cancel == cancel &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (nodeId == null ? 0 : nodeId!.hashCode) +
    (clearNode == null ? 0 : clearNode!.hashCode) +
    (providerId == null ? 0 : providerId!.hashCode) +
    (memberId == null ? 0 : memberId!.hashCode) +
    (plannedDate == null ? 0 : plannedDate!.hashCode) +
    (windowStart == null ? 0 : windowStart!.hashCode) +
    (windowEnd == null ? 0 : windowEnd!.hashCode) +
    (kind == null ? 0 : kind!.hashCode) +
    (taskSummary == null ? 0 : taskSummary!.hashCode) +
    (tasks.hashCode) +
    (cancel == null ? 0 : cancel!.hashCode) +
    (reason == null ? 0 : reason!.hashCode);

  @override
  String toString() => 'ShiftPatch[nodeId=$nodeId, clearNode=$clearNode, providerId=$providerId, memberId=$memberId, plannedDate=$plannedDate, windowStart=$windowStart, windowEnd=$windowEnd, kind=$kind, taskSummary=$taskSummary, tasks=$tasks, cancel=$cancel, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.nodeId != null) {
      json[r'node_id'] = this.nodeId;
    } else {
      json[r'node_id'] = null;
    }
    if (this.clearNode != null) {
      json[r'clear_node'] = this.clearNode;
    } else {
      json[r'clear_node'] = null;
    }
    if (this.providerId != null) {
      json[r'provider_id'] = this.providerId;
    } else {
      json[r'provider_id'] = null;
    }
    if (this.memberId != null) {
      json[r'member_id'] = this.memberId;
    } else {
      json[r'member_id'] = null;
    }
    if (this.plannedDate != null) {
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate!.toUtc());
    } else {
      json[r'planned_date'] = null;
    }
    if (this.windowStart != null) {
      json[r'window_start'] = this.windowStart;
    } else {
      json[r'window_start'] = null;
    }
    if (this.windowEnd != null) {
      json[r'window_end'] = this.windowEnd;
    } else {
      json[r'window_end'] = null;
    }
    if (this.kind != null) {
      json[r'kind'] = this.kind;
    } else {
      json[r'kind'] = null;
    }
    if (this.taskSummary != null) {
      json[r'task_summary'] = this.taskSummary;
    } else {
      json[r'task_summary'] = null;
    }
      json[r'tasks'] = this.tasks;
    if (this.cancel != null) {
      json[r'cancel'] = this.cancel;
    } else {
      json[r'cancel'] = null;
    }
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    return json;
  }

  /// Returns a new [ShiftPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShiftPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ShiftPatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ShiftPatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ShiftPatch(
        nodeId: mapValueOfType<String>(json, r'node_id'),
        clearNode: mapValueOfType<bool>(json, r'clear_node'),
        providerId: mapValueOfType<String>(json, r'provider_id'),
        memberId: mapValueOfType<String>(json, r'member_id'),
        plannedDate: mapDateTime(json, r'planned_date', r''),
        windowStart: mapValueOfType<String>(json, r'window_start'),
        windowEnd: mapValueOfType<String>(json, r'window_end'),
        kind: ShiftKind.fromJson(json[r'kind']),
        taskSummary: mapValueOfType<String>(json, r'task_summary'),
        tasks: json[r'tasks'] is Iterable
            ? (json[r'tasks'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        cancel: mapValueOfType<bool>(json, r'cancel'),
        reason: mapValueOfType<String>(json, r'reason'),
      );
    }
    return null;
  }

  static List<ShiftPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShiftPatch> mapFromJson(dynamic json) {
    final map = <String, ShiftPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShiftPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShiftPatch-objects as value to a dart map
  static Map<String, List<ShiftPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShiftPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShiftPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

