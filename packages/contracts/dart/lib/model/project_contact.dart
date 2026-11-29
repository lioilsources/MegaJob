//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProjectContact {
  /// Returns a new [ProjectContact] instance.
  ProjectContact({
    required this.userId,
    required this.name,
    required this.phone,
    required this.role,
    required this.notify,
    required this.addedAt,
  });

  String userId;

  String name;

  String phone;

  ContactRole role;

  ContactNotify notify;

  DateTime addedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProjectContact &&
    other.userId == userId &&
    other.name == name &&
    other.phone == phone &&
    other.role == role &&
    other.notify == notify &&
    other.addedAt == addedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (name.hashCode) +
    (phone.hashCode) +
    (role.hashCode) +
    (notify.hashCode) +
    (addedAt.hashCode);

  @override
  String toString() => 'ProjectContact[userId=$userId, name=$name, phone=$phone, role=$role, notify=$notify, addedAt=$addedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'user_id'] = this.userId;
      json[r'name'] = this.name;
      json[r'phone'] = this.phone;
      json[r'role'] = this.role;
      json[r'notify'] = this.notify;
      json[r'added_at'] = this.addedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ProjectContact] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProjectContact? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProjectContact[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ProjectContact[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ProjectContact(
        userId: mapValueOfType<String>(json, r'user_id')!,
        name: mapValueOfType<String>(json, r'name')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        role: ContactRole.fromJson(json[r'role'])!,
        notify: ContactNotify.fromJson(json[r'notify'])!,
        addedAt: mapDateTime(json, r'added_at', r'')!,
      );
    }
    return null;
  }

  static List<ProjectContact> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProjectContact>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProjectContact.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProjectContact> mapFromJson(dynamic json) {
    final map = <String, ProjectContact>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProjectContact.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProjectContact-objects as value to a dart map
  static Map<String, List<ProjectContact>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProjectContact>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProjectContact.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'user_id',
    'name',
    'phone',
    'role',
    'notify',
    'added_at',
  };
}

