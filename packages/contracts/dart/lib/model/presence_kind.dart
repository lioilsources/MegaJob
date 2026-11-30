//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class PresenceKind {
  /// Instantiate a new enum with the provided [value].
  const PresenceKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const enRoute = PresenceKind._(r'en_route');
  static const checkIn = PresenceKind._(r'check_in');
  static const checkOut = PresenceKind._(r'check_out');
  static const ping = PresenceKind._(r'ping');

  /// List of all possible values in this [enum][PresenceKind].
  static const values = <PresenceKind>[
    enRoute,
    checkIn,
    checkOut,
    ping,
  ];

  static PresenceKind? fromJson(dynamic value) => PresenceKindTypeTransformer().decode(value);

  static List<PresenceKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PresenceKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PresenceKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PresenceKind] to String,
/// and [decode] dynamic data back to [PresenceKind].
class PresenceKindTypeTransformer {
  factory PresenceKindTypeTransformer() => _instance ??= const PresenceKindTypeTransformer._();

  const PresenceKindTypeTransformer._();

  String encode(PresenceKind data) => data.value;

  /// Decodes a [dynamic value][data] to a PresenceKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PresenceKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'en_route': return PresenceKind.enRoute;
        case r'check_in': return PresenceKind.checkIn;
        case r'check_out': return PresenceKind.checkOut;
        case r'ping': return PresenceKind.ping;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PresenceKindTypeTransformer] instance.
  static PresenceKindTypeTransformer? _instance;
}

