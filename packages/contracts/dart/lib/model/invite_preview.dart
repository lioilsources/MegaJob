//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvitePreview {
  /// Returns a new [InvitePreview] instance.
  InvitePreview({
    required this.workspaceName,
    required this.kind,
    required this.phoneHint,
    this.emailHint,
    this.projectTitle,
    required this.status,
  });

  String workspaceName;

  InviteKind kind;

  /// The invited number with the middle digits hidden; empty for an invitation by e-mail.
  String phoneHint;

  /// The invited e-mail address, mostly hidden.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? emailHint;

  /// The job a customer invitation is for.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? projectTitle;

  InvitePreviewStatusEnum status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvitePreview &&
    other.workspaceName == workspaceName &&
    other.kind == kind &&
    other.phoneHint == phoneHint &&
    other.emailHint == emailHint &&
    other.projectTitle == projectTitle &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (workspaceName.hashCode) +
    (kind.hashCode) +
    (phoneHint.hashCode) +
    (emailHint == null ? 0 : emailHint!.hashCode) +
    (projectTitle == null ? 0 : projectTitle!.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'InvitePreview[workspaceName=$workspaceName, kind=$kind, phoneHint=$phoneHint, emailHint=$emailHint, projectTitle=$projectTitle, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'workspace_name'] = this.workspaceName;
      json[r'kind'] = this.kind;
      json[r'phone_hint'] = this.phoneHint;
    if (this.emailHint != null) {
      json[r'email_hint'] = this.emailHint;
    } else {
      json[r'email_hint'] = null;
    }
    if (this.projectTitle != null) {
      json[r'project_title'] = this.projectTitle;
    } else {
      json[r'project_title'] = null;
    }
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [InvitePreview] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvitePreview? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "InvitePreview[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "InvitePreview[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return InvitePreview(
        workspaceName: mapValueOfType<String>(json, r'workspace_name')!,
        kind: InviteKind.fromJson(json[r'kind'])!,
        phoneHint: mapValueOfType<String>(json, r'phone_hint')!,
        emailHint: mapValueOfType<String>(json, r'email_hint'),
        projectTitle: mapValueOfType<String>(json, r'project_title'),
        status: InvitePreviewStatusEnum.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<InvitePreview> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvitePreview>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvitePreview.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvitePreview> mapFromJson(dynamic json) {
    final map = <String, InvitePreview>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvitePreview.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvitePreview-objects as value to a dart map
  static Map<String, List<InvitePreview>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvitePreview>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvitePreview.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'workspace_name',
    'kind',
    'phone_hint',
    'status',
  };
}


class InvitePreviewStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const InvitePreviewStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const open = InvitePreviewStatusEnum._(r'open');
  static const accepted = InvitePreviewStatusEnum._(r'accepted');
  static const expired = InvitePreviewStatusEnum._(r'expired');

  /// List of all possible values in this [enum][InvitePreviewStatusEnum].
  static const values = <InvitePreviewStatusEnum>[
    open,
    accepted,
    expired,
  ];

  static InvitePreviewStatusEnum? fromJson(dynamic value) => InvitePreviewStatusEnumTypeTransformer().decode(value);

  static List<InvitePreviewStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvitePreviewStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvitePreviewStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [InvitePreviewStatusEnum] to String,
/// and [decode] dynamic data back to [InvitePreviewStatusEnum].
class InvitePreviewStatusEnumTypeTransformer {
  factory InvitePreviewStatusEnumTypeTransformer() => _instance ??= const InvitePreviewStatusEnumTypeTransformer._();

  const InvitePreviewStatusEnumTypeTransformer._();

  String encode(InvitePreviewStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a InvitePreviewStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  InvitePreviewStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'open': return InvitePreviewStatusEnum.open;
        case r'accepted': return InvitePreviewStatusEnum.accepted;
        case r'expired': return InvitePreviewStatusEnum.expired;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [InvitePreviewStatusEnumTypeTransformer] instance.
  static InvitePreviewStatusEnumTypeTransformer? _instance;
}


