//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ShiftStatus {
  /// Instantiate a new enum with the provided [value].
  const ShiftStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const offered = ShiftStatus._(r'offered');
  static const held = ShiftStatus._(r'held');
  static const firm = ShiftStatus._(r'firm');
  static const enRoute = ShiftStatus._(r'en_route');
  static const checkedIn = ShiftStatus._(r'checked_in');
  static const checkedOut = ShiftStatus._(r'checked_out');
  static const declined = ShiftStatus._(r'declined');
  static const released = ShiftStatus._(r'released');
  static const noShow = ShiftStatus._(r'no_show');
  static const cancelled = ShiftStatus._(r'cancelled');

  /// List of all possible values in this [enum][ShiftStatus].
  static const values = <ShiftStatus>[
    offered,
    held,
    firm,
    enRoute,
    checkedIn,
    checkedOut,
    declined,
    released,
    noShow,
    cancelled,
  ];

  static ShiftStatus? fromJson(dynamic value) => ShiftStatusTypeTransformer().decode(value);

  static List<ShiftStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ShiftStatus] to String,
/// and [decode] dynamic data back to [ShiftStatus].
class ShiftStatusTypeTransformer {
  factory ShiftStatusTypeTransformer() => _instance ??= const ShiftStatusTypeTransformer._();

  const ShiftStatusTypeTransformer._();

  String encode(ShiftStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a ShiftStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ShiftStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'offered': return ShiftStatus.offered;
        case r'held': return ShiftStatus.held;
        case r'firm': return ShiftStatus.firm;
        case r'en_route': return ShiftStatus.enRoute;
        case r'checked_in': return ShiftStatus.checkedIn;
        case r'checked_out': return ShiftStatus.checkedOut;
        case r'declined': return ShiftStatus.declined;
        case r'released': return ShiftStatus.released;
        case r'no_show': return ShiftStatus.noShow;
        case r'cancelled': return ShiftStatus.cancelled;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ShiftStatusTypeTransformer] instance.
  static ShiftStatusTypeTransformer? _instance;
}

