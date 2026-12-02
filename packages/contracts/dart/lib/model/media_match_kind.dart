//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class MediaMatchKind {
  /// Instantiate a new enum with the provided [value].
  const MediaMatchKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const exact = MediaMatchKind._(r'exact');
  static const similar = MediaMatchKind._(r'similar');

  /// List of all possible values in this [enum][MediaMatchKind].
  static const values = <MediaMatchKind>[
    exact,
    similar,
  ];

  static MediaMatchKind? fromJson(dynamic value) => MediaMatchKindTypeTransformer().decode(value);

  static List<MediaMatchKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaMatchKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaMatchKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MediaMatchKind] to String,
/// and [decode] dynamic data back to [MediaMatchKind].
class MediaMatchKindTypeTransformer {
  factory MediaMatchKindTypeTransformer() => _instance ??= const MediaMatchKindTypeTransformer._();

  const MediaMatchKindTypeTransformer._();

  String encode(MediaMatchKind data) => data.value;

  /// Decodes a [dynamic value][data] to a MediaMatchKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MediaMatchKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'exact': return MediaMatchKind.exact;
        case r'similar': return MediaMatchKind.similar;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MediaMatchKindTypeTransformer] instance.
  static MediaMatchKindTypeTransformer? _instance;
}

