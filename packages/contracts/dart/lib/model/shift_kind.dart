//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// micro (up to 2 h), half, day, block_day (one of several consecutive days).
class ShiftKind {
  /// Instantiate a new enum with the provided [value].
  const ShiftKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const micro = ShiftKind._(r'micro');
  static const half = ShiftKind._(r'half');
  static const day = ShiftKind._(r'day');
  static const blockDay = ShiftKind._(r'block_day');

  /// List of all possible values in this [enum][ShiftKind].
  static const values = <ShiftKind>[
    micro,
    half,
    day,
    blockDay,
  ];

  static ShiftKind? fromJson(dynamic value) => ShiftKindTypeTransformer().decode(value);

  static List<ShiftKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ShiftKind] to String,
/// and [decode] dynamic data back to [ShiftKind].
class ShiftKindTypeTransformer {
  factory ShiftKindTypeTransformer() => _instance ??= const ShiftKindTypeTransformer._();

  const ShiftKindTypeTransformer._();

  String encode(ShiftKind data) => data.value;

  /// Decodes a [dynamic value][data] to a ShiftKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ShiftKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'micro': return ShiftKind.micro;
        case r'half': return ShiftKind.half;
        case r'day': return ShiftKind.day;
        case r'block_day': return ShiftKind.blockDay;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ShiftKindTypeTransformer] instance.
  static ShiftKindTypeTransformer? _instance;
}

