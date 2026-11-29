//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// manager approves and pays; resident is on site; trusted co-approves changes.
class ContactRole {
  /// Instantiate a new enum with the provided [value].
  const ContactRole._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const manager = ContactRole._(r'manager');
  static const resident = ContactRole._(r'resident');
  static const trusted = ContactRole._(r'trusted');

  /// List of all possible values in this [enum][ContactRole].
  static const values = <ContactRole>[
    manager,
    resident,
    trusted,
  ];

  static ContactRole? fromJson(dynamic value) => ContactRoleTypeTransformer().decode(value);

  static List<ContactRole> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContactRole>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContactRole.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ContactRole] to String,
/// and [decode] dynamic data back to [ContactRole].
class ContactRoleTypeTransformer {
  factory ContactRoleTypeTransformer() => _instance ??= const ContactRoleTypeTransformer._();

  const ContactRoleTypeTransformer._();

  String encode(ContactRole data) => data.value;

  /// Decodes a [dynamic value][data] to a ContactRole.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ContactRole? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'manager': return ContactRole.manager;
        case r'resident': return ContactRole.resident;
        case r'trusted': return ContactRole.trusted;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ContactRoleTypeTransformer] instance.
  static ContactRoleTypeTransformer? _instance;
}

