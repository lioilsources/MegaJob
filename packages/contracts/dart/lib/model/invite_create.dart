//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InviteCreate {
  /// Returns a new [InviteCreate] instance.
  InviteCreate({
    required this.kind,
    this.phone,
    this.email,
    this.name,
    this.memberRole,
    this.projectId,
    this.contactRole,
    this.locale,
  });

  InviteKind kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? phone;

  /// The link is sent there; the person signs in with this address to accept.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  /// Name of the invited person. On accepting it becomes the person's name unless they already have one; they can change it (PATCH /v1/me). 
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  MemberRole? memberRole;

  /// Required for kind customer.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? projectId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ContactRole? contactRole;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  Locale? locale;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InviteCreate &&
    other.kind == kind &&
    other.phone == phone &&
    other.email == email &&
    other.name == name &&
    other.memberRole == memberRole &&
    other.projectId == projectId &&
    other.contactRole == contactRole &&
    other.locale == locale;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (phone == null ? 0 : phone!.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (memberRole == null ? 0 : memberRole!.hashCode) +
    (projectId == null ? 0 : projectId!.hashCode) +
    (contactRole == null ? 0 : contactRole!.hashCode) +
    (locale == null ? 0 : locale!.hashCode);

  @override
  String toString() => 'InviteCreate[kind=$kind, phone=$phone, email=$email, name=$name, memberRole=$memberRole, projectId=$projectId, contactRole=$contactRole, locale=$locale]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    if (this.phone != null) {
      json[r'phone'] = this.phone;
    } else {
      json[r'phone'] = null;
    }
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.memberRole != null) {
      json[r'member_role'] = this.memberRole;
    } else {
      json[r'member_role'] = null;
    }
    if (this.projectId != null) {
      json[r'project_id'] = this.projectId;
    } else {
      json[r'project_id'] = null;
    }
    if (this.contactRole != null) {
      json[r'contact_role'] = this.contactRole;
    } else {
      json[r'contact_role'] = null;
    }
    if (this.locale != null) {
      json[r'locale'] = this.locale;
    } else {
      json[r'locale'] = null;
    }
    return json;
  }

  /// Returns a new [InviteCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InviteCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InviteCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InviteCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InviteCreate(
        kind: InviteKind.fromJson(json[r'kind'])!,
        phone: mapValueOfType<String>(json, r'phone'),
        email: mapValueOfType<String>(json, r'email'),
        name: mapValueOfType<String>(json, r'name'),
        memberRole: MemberRole.fromJson(json[r'member_role']),
        projectId: mapValueOfType<String>(json, r'project_id'),
        contactRole: ContactRole.fromJson(json[r'contact_role']),
        locale: Locale.fromJson(json[r'locale']),
      );
    }
    return null;
  }

  static List<InviteCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InviteCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InviteCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InviteCreate> mapFromJson(dynamic json) {
    final map = <String, InviteCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InviteCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InviteCreate-objects as value to a dart map
  static Map<String, List<InviteCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InviteCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InviteCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
  };
}

