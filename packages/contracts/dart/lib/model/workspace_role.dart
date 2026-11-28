//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkspaceRole {
  /// Returns a new [WorkspaceRole] instance.
  WorkspaceRole({
    required this.id,
    required this.name,
    required this.role,
  });

  String id;

  String name;

  WorkspaceRoleRoleEnum role;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkspaceRole &&
    other.id == id &&
    other.name == name &&
    other.role == role;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (role.hashCode);

  @override
  String toString() => 'WorkspaceRole[id=$id, name=$name, role=$role]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'role'] = this.role;
    return json;
  }

  /// Returns a new [WorkspaceRole] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkspaceRole? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "WorkspaceRole[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "WorkspaceRole[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return WorkspaceRole(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        role: WorkspaceRoleRoleEnum.fromJson(json[r'role'])!,
      );
    }
    return null;
  }

  static List<WorkspaceRole> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkspaceRole>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkspaceRole.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkspaceRole> mapFromJson(dynamic json) {
    final map = <String, WorkspaceRole>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkspaceRole.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkspaceRole-objects as value to a dart map
  static Map<String, List<WorkspaceRole>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkspaceRole>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkspaceRole.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'role',
  };
}


class WorkspaceRoleRoleEnum {
  /// Instantiate a new enum with the provided [value].
  const WorkspaceRoleRoleEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const owner = WorkspaceRoleRoleEnum._(r'owner');
  static const coordinator = WorkspaceRoleRoleEnum._(r'coordinator');
  static const viewer = WorkspaceRoleRoleEnum._(r'viewer');

  /// List of all possible values in this [enum][WorkspaceRoleRoleEnum].
  static const values = <WorkspaceRoleRoleEnum>[
    owner,
    coordinator,
    viewer,
  ];

  static WorkspaceRoleRoleEnum? fromJson(dynamic value) => WorkspaceRoleRoleEnumTypeTransformer().decode(value);

  static List<WorkspaceRoleRoleEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkspaceRoleRoleEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkspaceRoleRoleEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [WorkspaceRoleRoleEnum] to String,
/// and [decode] dynamic data back to [WorkspaceRoleRoleEnum].
class WorkspaceRoleRoleEnumTypeTransformer {
  factory WorkspaceRoleRoleEnumTypeTransformer() => _instance ??= const WorkspaceRoleRoleEnumTypeTransformer._();

  const WorkspaceRoleRoleEnumTypeTransformer._();

  String encode(WorkspaceRoleRoleEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a WorkspaceRoleRoleEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  WorkspaceRoleRoleEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'owner': return WorkspaceRoleRoleEnum.owner;
        case r'coordinator': return WorkspaceRoleRoleEnum.coordinator;
        case r'viewer': return WorkspaceRoleRoleEnum.viewer;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [WorkspaceRoleRoleEnumTypeTransformer] instance.
  static WorkspaceRoleRoleEnumTypeTransformer? _instance;
}


