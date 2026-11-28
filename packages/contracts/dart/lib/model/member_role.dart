//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class MemberRole {
  /// Instantiate a new enum with the provided [value].
  const MemberRole._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const coordinator = MemberRole._(r'coordinator');
  static const viewer = MemberRole._(r'viewer');

  /// List of all possible values in this [enum][MemberRole].
  static const values = <MemberRole>[
    coordinator,
    viewer,
  ];

  static MemberRole? fromJson(dynamic value) => MemberRoleTypeTransformer().decode(value);

  static List<MemberRole> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MemberRole>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MemberRole.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MemberRole] to String,
/// and [decode] dynamic data back to [MemberRole].
class MemberRoleTypeTransformer {
  factory MemberRoleTypeTransformer() => _instance ??= const MemberRoleTypeTransformer._();

  const MemberRoleTypeTransformer._();

  String encode(MemberRole data) => data.value;

  /// Decodes a [dynamic value][data] to a MemberRole.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MemberRole? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'coordinator': return MemberRole.coordinator;
        case r'viewer': return MemberRole.viewer;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MemberRoleTypeTransformer] instance.
  static MemberRoleTypeTransformer? _instance;
}

