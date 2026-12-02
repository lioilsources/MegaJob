//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class MediaKind {
  /// Instantiate a new enum with the provided [value].
  const MediaKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const before = MediaKind._(r'before');
  static const after = MediaKind._(r'after');
  static const problem = MediaKind._(r'problem');
  static const other = MediaKind._(r'other');

  /// List of all possible values in this [enum][MediaKind].
  static const values = <MediaKind>[
    before,
    after,
    problem,
    other,
  ];

  static MediaKind? fromJson(dynamic value) => MediaKindTypeTransformer().decode(value);

  static List<MediaKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MediaKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MediaKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MediaKind] to String,
/// and [decode] dynamic data back to [MediaKind].
class MediaKindTypeTransformer {
  factory MediaKindTypeTransformer() => _instance ??= const MediaKindTypeTransformer._();

  const MediaKindTypeTransformer._();

  String encode(MediaKind data) => data.value;

  /// Decodes a [dynamic value][data] to a MediaKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MediaKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'before': return MediaKind.before;
        case r'after': return MediaKind.after;
        case r'problem': return MediaKind.problem;
        case r'other': return MediaKind.other;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MediaKindTypeTransformer] instance.
  static MediaKindTypeTransformer? _instance;
}

