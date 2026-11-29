//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class NetworkStatus {
  /// Instantiate a new enum with the provided [value].
  const NetworkStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const invited = NetworkStatus._(r'invited');
  static const active = NetworkStatus._(r'active');
  static const archived = NetworkStatus._(r'archived');

  /// List of all possible values in this [enum][NetworkStatus].
  static const values = <NetworkStatus>[
    invited,
    active,
    archived,
  ];

  static NetworkStatus? fromJson(dynamic value) => NetworkStatusTypeTransformer().decode(value);

  static List<NetworkStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NetworkStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NetworkStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NetworkStatus] to String,
/// and [decode] dynamic data back to [NetworkStatus].
class NetworkStatusTypeTransformer {
  factory NetworkStatusTypeTransformer() => _instance ??= const NetworkStatusTypeTransformer._();

  const NetworkStatusTypeTransformer._();

  String encode(NetworkStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a NetworkStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NetworkStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'invited': return NetworkStatus.invited;
        case r'active': return NetworkStatus.active;
        case r'archived': return NetworkStatus.archived;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [NetworkStatusTypeTransformer] instance.
  static NetworkStatusTypeTransformer? _instance;
}

