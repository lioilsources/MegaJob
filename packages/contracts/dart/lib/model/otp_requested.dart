//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class OtpRequested {
  /// Returns a new [OtpRequested] instance.
  OtpRequested({
    this.phone,
    this.email,
    required this.expiresIn,
    required this.resendAfter,
  });

  /// The number in E.164 the code was sent to.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? phone;

  /// The normalized e-mail address, when the code was asked for by e-mail.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  /// Seconds the code stays valid.
  int expiresIn;

  /// Seconds before another code can be requested.
  int resendAfter;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OtpRequested &&
    other.phone == phone &&
    other.email == email &&
    other.expiresIn == expiresIn &&
    other.resendAfter == resendAfter;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (phone == null ? 0 : phone!.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (expiresIn.hashCode) +
    (resendAfter.hashCode);

  @override
  String toString() => 'OtpRequested[phone=$phone, email=$email, expiresIn=$expiresIn, resendAfter=$resendAfter]';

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
      json[r'expires_in'] = this.expiresIn;
      json[r'resend_after'] = this.resendAfter;
    return json;
  }

  /// Returns a new [OtpRequested] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OtpRequested? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "OtpRequested[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "OtpRequested[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return OtpRequested(
        phone: mapValueOfType<String>(json, r'phone'),
        email: mapValueOfType<String>(json, r'email'),
        expiresIn: mapValueOfType<int>(json, r'expires_in')!,
        resendAfter: mapValueOfType<int>(json, r'resend_after')!,
      );
    }
    return null;
  }

  static List<OtpRequested> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OtpRequested>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OtpRequested.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OtpRequested> mapFromJson(dynamic json) {
    final map = <String, OtpRequested>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OtpRequested.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OtpRequested-objects as value to a dart map
  static Map<String, List<OtpRequested>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OtpRequested>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OtpRequested.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'expires_in',
    'resend_after',
  };
}

