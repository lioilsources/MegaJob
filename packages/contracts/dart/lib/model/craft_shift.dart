//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CraftShift {
  /// Returns a new [CraftShift] instance.
  CraftShift({
    required this.id,
    required this.workspaceId,
    required this.workspaceName,
    required this.projectTitle,
    this.nodeTitle,
    this.addressText,
    this.accessNote,
    required this.plannedDate,
    required this.windowStart,
    required this.windowEnd,
    required this.kind,
    required this.taskSummary,
    this.tasks = const [],
    required this.status,
    required this.freezeAt,
    this.firmAt,
  });

  String id;

  String workspaceId;

  String workspaceName;

  String projectTitle;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeTitle;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? addressText;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? accessNote;

  DateTime plannedDate;

  String windowStart;

  String windowEnd;

  ShiftKind kind;

  String taskSummary;

  List<String> tasks;

  ShiftStatus status;

  /// From then on a held shift is firm.
  DateTime freezeAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? firmAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CraftShift &&
    other.id == id &&
    other.workspaceId == workspaceId &&
    other.workspaceName == workspaceName &&
    other.projectTitle == projectTitle &&
    other.nodeTitle == nodeTitle &&
    other.addressText == addressText &&
    other.accessNote == accessNote &&
    other.plannedDate == plannedDate &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.kind == kind &&
    other.taskSummary == taskSummary &&
    _deepEquality.equals(other.tasks, tasks) &&
    other.status == status &&
    other.freezeAt == freezeAt &&
    other.firmAt == firmAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (workspaceId.hashCode) +
    (workspaceName.hashCode) +
    (projectTitle.hashCode) +
    (nodeTitle == null ? 0 : nodeTitle!.hashCode) +
    (addressText == null ? 0 : addressText!.hashCode) +
    (accessNote == null ? 0 : accessNote!.hashCode) +
    (plannedDate.hashCode) +
    (windowStart.hashCode) +
    (windowEnd.hashCode) +
    (kind.hashCode) +
    (taskSummary.hashCode) +
    (tasks.hashCode) +
    (status.hashCode) +
    (freezeAt.hashCode) +
    (firmAt == null ? 0 : firmAt!.hashCode);

  @override
  String toString() => 'CraftShift[id=$id, workspaceId=$workspaceId, workspaceName=$workspaceName, projectTitle=$projectTitle, nodeTitle=$nodeTitle, addressText=$addressText, accessNote=$accessNote, plannedDate=$plannedDate, windowStart=$windowStart, windowEnd=$windowEnd, kind=$kind, taskSummary=$taskSummary, tasks=$tasks, status=$status, freezeAt=$freezeAt, firmAt=$firmAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'workspace_id'] = this.workspaceId;
      json[r'workspace_name'] = this.workspaceName;
      json[r'project_title'] = this.projectTitle;
    if (this.nodeTitle != null) {
      json[r'node_title'] = this.nodeTitle;
    } else {
      json[r'node_title'] = null;
    }
    if (this.addressText != null) {
      json[r'address_text'] = this.addressText;
    } else {
      json[r'address_text'] = null;
    }
    if (this.accessNote != null) {
      json[r'access_note'] = this.accessNote;
    } else {
      json[r'access_note'] = null;
    }
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate.toUtc());
      json[r'window_start'] = this.windowStart;
      json[r'window_end'] = this.windowEnd;
      json[r'kind'] = this.kind;
      json[r'task_summary'] = this.taskSummary;
      json[r'tasks'] = this.tasks;
      json[r'status'] = this.status;
      json[r'freeze_at'] = this.freezeAt.toUtc().toIso8601String();
    if (this.firmAt != null) {
      json[r'firm_at'] = this.firmAt!.toUtc().toIso8601String();
    } else {
      json[r'firm_at'] = null;
    }
    return json;
  }

  /// Returns a new [CraftShift] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CraftShift? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CraftShift[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CraftShift[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CraftShift(
        id: mapValueOfType<String>(json, r'id')!,
        workspaceId: mapValueOfType<String>(json, r'workspace_id')!,
        workspaceName: mapValueOfType<String>(json, r'workspace_name')!,
        projectTitle: mapValueOfType<String>(json, r'project_title')!,
        nodeTitle: mapValueOfType<String>(json, r'node_title'),
        addressText: mapValueOfType<String>(json, r'address_text'),
        accessNote: mapValueOfType<String>(json, r'access_note'),
        plannedDate: mapDateTime(json, r'planned_date', r'')!,
        windowStart: mapValueOfType<String>(json, r'window_start')!,
        windowEnd: mapValueOfType<String>(json, r'window_end')!,
        kind: ShiftKind.fromJson(json[r'kind'])!,
        taskSummary: mapValueOfType<String>(json, r'task_summary')!,
        tasks: json[r'tasks'] is Iterable
            ? (json[r'tasks'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        status: ShiftStatus.fromJson(json[r'status'])!,
        freezeAt: mapDateTime(json, r'freeze_at', r'')!,
        firmAt: mapDateTime(json, r'firm_at', r''),
      );
    }
    return null;
  }

  static List<CraftShift> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CraftShift>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CraftShift.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CraftShift> mapFromJson(dynamic json) {
    final map = <String, CraftShift>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CraftShift.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CraftShift-objects as value to a dart map
  static Map<String, List<CraftShift>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CraftShift>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CraftShift.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'workspace_id',
    'workspace_name',
    'project_title',
    'planned_date',
    'window_start',
    'window_end',
    'kind',
    'task_summary',
    'tasks',
    'status',
    'freeze_at',
  };
}

