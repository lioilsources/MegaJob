//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// Layer and package form the tree; other kinds get behaviour in phase 2.
class NodeKind {
  /// Instantiate a new enum with the provided [value].
  const NodeKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const layer = NodeKind._(r'layer');
  static const package = NodeKind._(r'package');
  static const inspection = NodeKind._(r'inspection');
  static const delivery = NodeKind._(r'delivery');
  static const service = NodeKind._(r'service');
  static const approval = NodeKind._(r'approval');
  static const gate = NodeKind._(r'gate');
  static const wait = NodeKind._(r'wait');

  /// List of all possible values in this [enum][NodeKind].
  static const values = <NodeKind>[
    layer,
    package,
    inspection,
    delivery,
    service,
    approval,
    gate,
    wait,
  ];

  static NodeKind? fromJson(dynamic value) => NodeKindTypeTransformer().decode(value);

  static List<NodeKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NodeKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NodeKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NodeKind] to String,
/// and [decode] dynamic data back to [NodeKind].
class NodeKindTypeTransformer {
  factory NodeKindTypeTransformer() => _instance ??= const NodeKindTypeTransformer._();

  const NodeKindTypeTransformer._();

  String encode(NodeKind data) => data.value;

  /// Decodes a [dynamic value][data] to a NodeKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NodeKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'layer': return NodeKind.layer;
        case r'package': return NodeKind.package;
        case r'inspection': return NodeKind.inspection;
        case r'delivery': return NodeKind.delivery;
        case r'service': return NodeKind.service;
        case r'approval': return NodeKind.approval;
        case r'gate': return NodeKind.gate;
        case r'wait': return NodeKind.wait;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [NodeKindTypeTransformer] instance.
  static NodeKindTypeTransformer? _instance;
}

