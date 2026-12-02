//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DistanceBucket {
  /// Instantiate a new enum with the provided [value].
  const DistanceBucket._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const in_ = DistanceBucket._(r'in');
  static const near = DistanceBucket._(r'near');
  static const far = DistanceBucket._(r'far');

  /// List of all possible values in this [enum][DistanceBucket].
  static const values = <DistanceBucket>[
    in_,
    near,
    far,
  ];

  static DistanceBucket? fromJson(dynamic value) => DistanceBucketTypeTransformer().decode(value);

  static List<DistanceBucket> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DistanceBucket>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DistanceBucket.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DistanceBucket] to String,
/// and [decode] dynamic data back to [DistanceBucket].
class DistanceBucketTypeTransformer {
  factory DistanceBucketTypeTransformer() => _instance ??= const DistanceBucketTypeTransformer._();

  const DistanceBucketTypeTransformer._();

  String encode(DistanceBucket data) => data.value;

  /// Decodes a [dynamic value][data] to a DistanceBucket.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DistanceBucket? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'in': return DistanceBucket.in_;
        case r'near': return DistanceBucket.near;
        case r'far': return DistanceBucket.far;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [DistanceBucketTypeTransformer] instance.
  static DistanceBucketTypeTransformer? _instance;
}

