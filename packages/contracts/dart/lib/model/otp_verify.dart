//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OtpVerify {
  /// Returns a new [OtpVerify] instance.
  OtpVerify({
    this.phone,
    this.email,
    required this.code,
    required this.client,
    this.locale,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? phone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  String code;

  OtpVerifyClientEnum client;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  Locale? locale;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OtpVerify &&
    other.phone == phone &&
    other.email == email &&
    other.code == code &&
    other.client == client &&
    other.locale == locale;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (phone == null ? 0 : phone!.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (code.hashCode) +
    (client.hashCode) +
    (locale == null ? 0 : locale!.hashCode);

  @override
  String toString() => 'OtpVerify[phone=$phone, email=$email, code=$code, client=$client, locale=$locale]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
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
      json[r'code'] = this.code;
      json[r'client'] = this.client;
    if (this.locale != null) {
      json[r'locale'] = this.locale;
    } else {
      json[r'locale'] = null;
    }
    return json;
  }

  /// Returns a new [OtpVerify] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OtpVerify? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OtpVerify[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "OtpVerify[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return OtpVerify(
        phone: mapValueOfType<String>(json, r'phone'),
        email: mapValueOfType<String>(json, r'email'),
        code: mapValueOfType<String>(json, r'code')!,
        client: OtpVerifyClientEnum.fromJson(json[r'client'])!,
        locale: Locale.fromJson(json[r'locale']),
      );
    }
    return null;
  }

  static List<OtpVerify> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OtpVerify>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OtpVerify.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OtpVerify> mapFromJson(dynamic json) {
    final map = <String, OtpVerify>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OtpVerify.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OtpVerify-objects as value to a dart map
  static Map<String, List<OtpVerify>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OtpVerify>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OtpVerify.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'client',
  };
}


class OtpVerifyClientEnum {
  /// Instantiate a new enum with the provided [value].
  const OtpVerifyClientEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const web = OtpVerifyClientEnum._(r'web');
  static const mobile = OtpVerifyClientEnum._(r'mobile');

  /// List of all possible values in this [enum][OtpVerifyClientEnum].
  static const values = <OtpVerifyClientEnum>[
    web,
    mobile,
  ];

  static OtpVerifyClientEnum? fromJson(dynamic value) => OtpVerifyClientEnumTypeTransformer().decode(value);

  static List<OtpVerifyClientEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OtpVerifyClientEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OtpVerifyClientEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [OtpVerifyClientEnum] to String,
/// and [decode] dynamic data back to [OtpVerifyClientEnum].
class OtpVerifyClientEnumTypeTransformer {
  factory OtpVerifyClientEnumTypeTransformer() => _instance ??= const OtpVerifyClientEnumTypeTransformer._();

  const OtpVerifyClientEnumTypeTransformer._();

  String encode(OtpVerifyClientEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a OtpVerifyClientEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  OtpVerifyClientEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'web': return OtpVerifyClientEnum.web;
        case r'mobile': return OtpVerifyClientEnum.mobile;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [OtpVerifyClientEnumTypeTransformer] instance.
  static OtpVerifyClientEnumTypeTransformer? _instance;
}


