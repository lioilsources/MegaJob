//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Invite {
  /// Returns a new [Invite] instance.
  Invite({
    required this.id,
    required this.kind,
    this.memberRole,
    required this.phone,
    this.email,
    this.name,
    this.projectId,
    this.contactRole,
    required this.createdAt,
    required this.expiresAt,
    this.acceptedAt,
  });

  String id;

  InviteKind kind;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  MemberRole? memberRole;

  /// Empty for an invitation by e-mail.
  String phone;

  /// Set for an invitation by e-mail.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  /// Name the coordinator gave the invited person; missing when none.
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
  String? projectId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ContactRole? contactRole;

  DateTime createdAt;

  DateTime expiresAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? acceptedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Invite &&
    other.id == id &&
    other.kind == kind &&
    other.memberRole == memberRole &&
    other.phone == phone &&
    other.email == email &&
    other.name == name &&
    other.projectId == projectId &&
    other.contactRole == contactRole &&
    other.createdAt == createdAt &&
    other.expiresAt == expiresAt &&
    other.acceptedAt == acceptedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (memberRole == null ? 0 : memberRole!.hashCode) +
    (phone.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (projectId == null ? 0 : projectId!.hashCode) +
    (contactRole == null ? 0 : contactRole!.hashCode) +
    (createdAt.hashCode) +
    (expiresAt.hashCode) +
    (acceptedAt == null ? 0 : acceptedAt!.hashCode);

  @override
  String toString() => 'Invite[id=$id, kind=$kind, memberRole=$memberRole, phone=$phone, email=$email, name=$name, projectId=$projectId, contactRole=$contactRole, createdAt=$createdAt, expiresAt=$expiresAt, acceptedAt=$acceptedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
    if (this.memberRole != null) {
      json[r'member_role'] = this.memberRole;
    } else {
      json[r'member_role'] = null;
    }
      json[r'phone'] = this.phone;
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
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'expires_at'] = this.expiresAt.toUtc().toIso8601String();
    if (this.acceptedAt != null) {
      json[r'accepted_at'] = this.acceptedAt!.toUtc().toIso8601String();
    } else {
      json[r'accepted_at'] = null;
    }
    return json;
  }

  /// Returns a new [Invite] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Invite? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Invite[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Invite[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Invite(
        id: mapValueOfType<String>(json, r'id')!,
        kind: InviteKind.fromJson(json[r'kind'])!,
        memberRole: MemberRole.fromJson(json[r'member_role']),
        phone: mapValueOfType<String>(json, r'phone')!,
        email: mapValueOfType<String>(json, r'email'),
        name: mapValueOfType<String>(json, r'name'),
        projectId: mapValueOfType<String>(json, r'project_id'),
        contactRole: ContactRole.fromJson(json[r'contact_role']),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        expiresAt: mapDateTime(json, r'expires_at', r'')!,
        acceptedAt: mapDateTime(json, r'accepted_at', r''),
      );
    }
    return null;
  }

  static List<Invite> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Invite>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Invite.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Invite> mapFromJson(dynamic json) {
    final map = <String, Invite>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Invite.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Invite-objects as value to a dart map
  static Map<String, List<Invite>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Invite>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Invite.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'phone',
    'created_at',
    'expires_at',
  };
}

