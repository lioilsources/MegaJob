//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Node {
  /// Returns a new [Node] instance.
  Node({
    required this.id,
    this.parentId,
    required this.kind,
    required this.title,
    required this.position,
    required this.status,
    this.plannedStart,
    this.plannedEnd,
    this.tradeTags = const [],
    this.delegatedProviderId,
    required this.editable,
  });

  String id;

  /// Absent at the top level.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? parentId;

  NodeKind kind;

  String title;

  /// Index among siblings, from 0.
  int position;

  NodeStatus status;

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

  List<String> tradeTags;

  /// The crew whose lead manages everything below this node (B6).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? delegatedProviderId;

  /// Whether the caller may change or move this node.
  bool editable;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Node &&
    other.id == id &&
    other.parentId == parentId &&
    other.kind == kind &&
    other.title == title &&
    other.position == position &&
    other.status == status &&
    other.plannedStart == plannedStart &&
    other.plannedEnd == plannedEnd &&
    _deepEquality.equals(other.tradeTags, tradeTags) &&
    other.delegatedProviderId == delegatedProviderId &&
    other.editable == editable;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (parentId == null ? 0 : parentId!.hashCode) +
    (kind.hashCode) +
    (title.hashCode) +
    (position.hashCode) +
    (status.hashCode) +
    (plannedStart == null ? 0 : plannedStart!.hashCode) +
    (plannedEnd == null ? 0 : plannedEnd!.hashCode) +
    (tradeTags.hashCode) +
    (delegatedProviderId == null ? 0 : delegatedProviderId!.hashCode) +
    (editable.hashCode);

  @override
  String toString() => 'Node[id=$id, parentId=$parentId, kind=$kind, title=$title, position=$position, status=$status, plannedStart=$plannedStart, plannedEnd=$plannedEnd, tradeTags=$tradeTags, delegatedProviderId=$delegatedProviderId, editable=$editable]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
    if (this.parentId != null) {
      json[r'parent_id'] = this.parentId;
    } else {
      json[r'parent_id'] = null;
    }
      json[r'kind'] = this.kind;
      json[r'title'] = this.title;
      json[r'position'] = this.position;
      json[r'status'] = this.status;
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
      json[r'trade_tags'] = this.tradeTags;
    if (this.delegatedProviderId != null) {
      json[r'delegated_provider_id'] = this.delegatedProviderId;
    } else {
      json[r'delegated_provider_id'] = null;
    }
      json[r'editable'] = this.editable;
    return json;
  }

  /// Returns a new [Node] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Node? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Node[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Node[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Node(
        id: mapValueOfType<String>(json, r'id')!,
        parentId: mapValueOfType<String>(json, r'parent_id'),
        kind: NodeKind.fromJson(json[r'kind'])!,
        title: mapValueOfType<String>(json, r'title')!,
        position: mapValueOfType<int>(json, r'position')!,
        status: NodeStatus.fromJson(json[r'status'])!,
        plannedStart: mapDateTime(json, r'planned_start', r''),
        plannedEnd: mapDateTime(json, r'planned_end', r''),
        tradeTags: json[r'trade_tags'] is Iterable
            ? (json[r'trade_tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        delegatedProviderId: mapValueOfType<String>(json, r'delegated_provider_id'),
        editable: mapValueOfType<bool>(json, r'editable')!,
      );
    }
    return null;
  }

  static List<Node> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Node>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Node.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Node> mapFromJson(dynamic json) {
    final map = <String, Node>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Node.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Node-objects as value to a dart map
  static Map<String, List<Node>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Node>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Node.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'title',
    'position',
    'status',
    'trade_tags',
    'editable',
  };
}

