//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NodePatch {
  /// Returns a new [NodePatch] instance.
  NodePatch({
    this.kind,
    this.title,
    this.status,
    this.tradeTags = const [],
    this.plannedStart,
    this.plannedEnd,
    this.clearDates,
    this.delegatedProviderId,
    this.clearDelegation,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  NodeKind? kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  NodeStatus? status;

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

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? clearDates;

  /// Delegate the node to a crew of the workspace network (owner, coordinator).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? delegatedProviderId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? clearDelegation;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NodePatch &&
    other.kind == kind &&
    other.title == title &&
    other.status == status &&
    _deepEquality.equals(other.tradeTags, tradeTags) &&
    other.plannedStart == plannedStart &&
    other.plannedEnd == plannedEnd &&
    other.clearDates == clearDates &&
    other.delegatedProviderId == delegatedProviderId &&
    other.clearDelegation == clearDelegation;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind == null ? 0 : kind!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (tradeTags.hashCode) +
    (plannedStart == null ? 0 : plannedStart!.hashCode) +
    (plannedEnd == null ? 0 : plannedEnd!.hashCode) +
    (clearDates == null ? 0 : clearDates!.hashCode) +
    (delegatedProviderId == null ? 0 : delegatedProviderId!.hashCode) +
    (clearDelegation == null ? 0 : clearDelegation!.hashCode);

  @override
  String toString() => 'NodePatch[kind=$kind, title=$title, status=$status, tradeTags=$tradeTags, plannedStart=$plannedStart, plannedEnd=$plannedEnd, clearDates=$clearDates, delegatedProviderId=$delegatedProviderId, clearDelegation=$clearDelegation]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.kind != null) {
      json[r'kind'] = this.kind;
    } else {
      json[r'kind'] = null;
    }
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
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
    if (this.clearDates != null) {
      json[r'clear_dates'] = this.clearDates;
    } else {
      json[r'clear_dates'] = null;
    }
    if (this.delegatedProviderId != null) {
      json[r'delegated_provider_id'] = this.delegatedProviderId;
    } else {
      json[r'delegated_provider_id'] = null;
    }
    if (this.clearDelegation != null) {
      json[r'clear_delegation'] = this.clearDelegation;
    } else {
      json[r'clear_delegation'] = null;
    }
    return json;
  }

  /// Returns a new [NodePatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NodePatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NodePatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "NodePatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return NodePatch(
        kind: NodeKind.fromJson(json[r'kind']),
        title: mapValueOfType<String>(json, r'title'),
        status: NodeStatus.fromJson(json[r'status']),
        tradeTags: json[r'trade_tags'] is Iterable
            ? (json[r'trade_tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        plannedStart: mapDateTime(json, r'planned_start', r''),
        plannedEnd: mapDateTime(json, r'planned_end', r''),
        clearDates: mapValueOfType<bool>(json, r'clear_dates'),
        delegatedProviderId: mapValueOfType<String>(json, r'delegated_provider_id'),
        clearDelegation: mapValueOfType<bool>(json, r'clear_delegation'),
      );
    }
    return null;
  }

  static List<NodePatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NodePatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NodePatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NodePatch> mapFromJson(dynamic json) {
    final map = <String, NodePatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NodePatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NodePatch-objects as value to a dart map
  static Map<String, List<NodePatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NodePatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NodePatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

