//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// provider = craftsman or crew; member = colleague in the workspace; customer = contact of one job.
class InviteKind {
  /// Instantiate a new enum with the provided [value].
  const InviteKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const provider = InviteKind._(r'provider');
  static const member = InviteKind._(r'member');
  static const customer = InviteKind._(r'customer');

  /// List of all possible values in this [enum][InviteKind].
  static const values = <InviteKind>[
    provider,
    member,
    customer,
  ];

  static InviteKind? fromJson(dynamic value) => InviteKindTypeTransformer().decode(value);

  static List<InviteKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InviteKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InviteKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InviteKind] to String,
/// and [decode] dynamic data back to [InviteKind].
class InviteKindTypeTransformer {
  factory InviteKindTypeTransformer() => _instance ??= const InviteKindTypeTransformer._();

  const InviteKindTypeTransformer._();

  String encode(InviteKind data) => data.value;

  /// Decodes a [dynamic value][data] to a InviteKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InviteKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'provider': return InviteKind.provider;
        case r'member': return InviteKind.member;
        case r'customer': return InviteKind.customer;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InviteKindTypeTransformer] instance.
  static InviteKindTypeTransformer? _instance;
}

