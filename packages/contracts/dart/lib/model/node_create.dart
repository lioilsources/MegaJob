//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NodeCreate {
  /// Returns a new [NodeCreate] instance.
  NodeCreate({
    this.parentId,
    required this.kind,
    required this.title,
    this.position,
    this.tradeTags = const [],
    this.plannedStart,
    this.plannedEnd,
  });

  /// Absent for the top level.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? parentId;

  NodeKind kind;

  String title;

  /// Index among siblings; later siblings move one down. Absent appends.
  ///
  /// Minimum value: 0
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? position;

  List<String> tradeTags;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? plannedStart;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? plannedEnd;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NodeCreate &&
    other.parentId == parentId &&
    other.kind == kind &&
    other.title == title &&
    other.position == position &&
    _deepEquality.equals(other.tradeTags, tradeTags) &&
    other.plannedStart == plannedStart &&
    other.plannedEnd == plannedEnd;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (parentId == null ? 0 : parentId!.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (position == null ? 0 : position!.hashCode) +
    (tradeTags.hashCode) +
    (plannedStart == null ? 0 : plannedStart!.hashCode) +
    (plannedEnd == null ? 0 : plannedEnd!.hashCode);

  @override
  String toString() => 'NodeCreate[parentId=$parentId, kind=$kind, title=$title, position=$position, tradeTags=$tradeTags, plannedStart=$plannedStart, plannedEnd=$plannedEnd]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.parentId != null) {
      json[r'parent_id'] = this.parentId;
    } else {
      json[r'parent_id'] = null;
    }
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
    if (this.position != null) {
      json[r'position'] = this.position;
    } else {
      json[r'position'] = null;
    }
      json[r'trade_tags'] = this.tradeTags;
    if (this.plannedStart != null) {
      json[r'planned_start'] = _dateFormatter.format(this.plannedStart!.toUtc());
    } else {
      json[r'planned_start'] = null;
    }
    if (this.plannedEnd != null) {
      json[r'planned_end'] = _dateFormatter.format(this.plannedEnd!.toUtc());
    } else {
      json[r'planned_end'] = null;
    }
    return json;
  }

  /// Returns a new [NodeCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NodeCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NodeCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "NodeCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return NodeCreate(
        parentId: mapValueOfType<String>(json, r'parent_id'),
        kind: NodeKind.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        position: mapValueOfType<int>(json, r'position'),
        tradeTags: json[r'trade_tags'] is Iterable
            ? (json[r'trade_tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        plannedStart: mapDateTime(json, r'planned_start', r''),
        plannedEnd: mapDateTime(json, r'planned_end', r''),
      );
    }
    return null;
  }

  static List<NodeCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NodeCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NodeCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NodeCreate> mapFromJson(dynamic json) {
    final map = <String, NodeCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NodeCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NodeCreate-objects as value to a dart map
  static Map<String, List<NodeCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NodeCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NodeCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'title',
  };
}

