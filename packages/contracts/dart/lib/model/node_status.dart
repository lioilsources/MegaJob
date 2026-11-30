//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class NodeStatus {
  /// Instantiate a new enum with the provided [value].
  const NodeStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const planned = NodeStatus._(r'planned');
  static const ready = NodeStatus._(r'ready');
  static const inProgress = NodeStatus._(r'in_progress');
  static const done = NodeStatus._(r'done');
  static const cancelled = NodeStatus._(r'cancelled');

  /// List of all possible values in this [enum][NodeStatus].
  static const values = <NodeStatus>[
    planned,
    ready,
    inProgress,
    done,
    cancelled,
  ];

  static NodeStatus? fromJson(dynamic value) => NodeStatusTypeTransformer().decode(value);

  static List<NodeStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NodeStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NodeStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NodeStatus] to String,
/// and [decode] dynamic data back to [NodeStatus].
class NodeStatusTypeTransformer {
  factory NodeStatusTypeTransformer() => _instance ??= const NodeStatusTypeTransformer._();

  const NodeStatusTypeTransformer._();

  String encode(NodeStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a NodeStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NodeStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'planned': return NodeStatus.planned;
        case r'ready': return NodeStatus.ready;
        case r'in_progress': return NodeStatus.inProgress;
        case r'done': return NodeStatus.done;
        case r'cancelled': return NodeStatus.cancelled;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [NodeStatusTypeTransformer] instance.
  static NodeStatusTypeTransformer? _instance;
}

