//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Me {
  /// Returns a new [Me] instance.
  Me({
    required this.id,
    required this.phone,
    this.email,
    required this.name,
    required this.locale,
    this.roles = const [],
    this.workspaces = const [],
  });

  String id;

  /// Empty for a user who signs in by e-mail only.
  String phone;

  /// Missing for a user who signs in by phone only.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  String name;

  Locale locale;

  /// Global roles.
  List<MeRolesEnum> roles;

  List<WorkspaceRole> workspaces;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Me &&
    other.id == id &&
    other.phone == phone &&
    other.email == email &&
    other.name == name &&
    other.locale == locale &&
    _deepEquality.equals(other.roles, roles) &&
    _deepEquality.equals(other.workspaces, workspaces);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (phone.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (name.hashCode) +
    (locale.hashCode) +
    (roles.hashCode) +
    (workspaces.hashCode);

  @override
  String toString() => 'Me[id=$id, phone=$phone, email=$email, name=$name, locale=$locale, roles=$roles, workspaces=$workspaces]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'phone'] = this.phone;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
      json[r'name'] = this.name;
      json[r'locale'] = this.locale;
      json[r'roles'] = this.roles;
      json[r'workspaces'] = this.workspaces;
    return json;
  }

  /// Returns a new [Me] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Me? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Me[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Me[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Me(
        id: mapValueOfType<String>(json, r'id')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        email: mapValueOfType<String>(json, r'email'),
        name: mapValueOfType<String>(json, r'name')!,
        locale: Locale.fromJson(json[r'locale'])!,
        roles: MeRolesEnum.listFromJson(json[r'roles']),
        workspaces: WorkspaceRole.listFromJson(json[r'workspaces']),
      );
    }
    return null;
  }

  static List<Me> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Me>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Me.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Me> mapFromJson(dynamic json) {
    final map = <String, Me>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Me.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Me-objects as value to a dart map
  static Map<String, List<Me>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Me>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Me.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'phone',
    'name',
    'locale',
    'roles',
    'workspaces',
  };
}


class MeRolesEnum {
  /// Instantiate a new enum with the provided [value].
  const MeRolesEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const admin = MeRolesEnum._(r'admin');

  /// List of all possible values in this [enum][MeRolesEnum].
  static const values = <MeRolesEnum>[
    admin,
  ];

  static MeRolesEnum? fromJson(dynamic value) => MeRolesEnumTypeTransformer().decode(value);

  static List<MeRolesEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MeRolesEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MeRolesEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MeRolesEnum] to String,
/// and [decode] dynamic data back to [MeRolesEnum].
class MeRolesEnumTypeTransformer {
  factory MeRolesEnumTypeTransformer() => _instance ??= const MeRolesEnumTypeTransformer._();

  const MeRolesEnumTypeTransformer._();

  String encode(MeRolesEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a MeRolesEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MeRolesEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'admin': return MeRolesEnum.admin;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [MeRolesEnumTypeTransformer] instance.
  static MeRolesEnumTypeTransformer? _instance;
}


