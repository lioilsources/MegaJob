//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PresenceCapture {
  /// Returns a new [PresenceCapture] instance.
  PresenceCapture({
    required this.kind,
    this.lat,
    this.lon,
    this.accuracyM,
    required this.capturedAt,
    this.mockLocation,
    this.attestation,
  });

  PresenceKind kind;

  /// Minimum value: -90
  /// Maximum value: 90
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  double? lat;

  /// Minimum value: -180
  /// Maximum value: 180
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  double? lon;

  /// Minimum value: 0
  /// Maximum value: 100000
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? accuracyM;

  DateTime capturedAt;

  /// The device reported a simulated position.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? mockLocation;

  /// Device integrity token; not checked yet (attestation_ok stays empty).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? attestation;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PresenceCapture &&
    other.kind == kind &&
    other.lat == lat &&
    other.lon == lon &&
    other.accuracyM == accuracyM &&
    other.capturedAt == capturedAt &&
    other.mockLocation == mockLocation &&
    other.attestation == attestation;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (lat == null ? 0 : lat!.hashCode) +
    (lon == null ? 0 : lon!.hashCode) +
    (accuracyM == null ? 0 : accuracyM!.hashCode) +
    (capturedAt.hashCode) +
    (mockLocation == null ? 0 : mockLocation!.hashCode) +
    (attestation == null ? 0 : attestation!.hashCode);

  @override
  String toString() => 'PresenceCapture[kind=$kind, lat=$lat, lon=$lon, accuracyM=$accuracyM, capturedAt=$capturedAt, mockLocation=$mockLocation, attestation=$attestation]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    if (this.lat != null) {
      json[r'lat'] = this.lat;
    } else {
      json[r'lat'] = null;
    }
    if (this.lon != null) {
      json[r'lon'] = this.lon;
    } else {
      json[r'lon'] = null;
    }
    if (this.accuracyM != null) {
      json[r'accuracy_m'] = this.accuracyM;
    } else {
      json[r'accuracy_m'] = null;
    }
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
    if (this.mockLocation != null) {
      json[r'mock_location'] = this.mockLocation;
    } else {
      json[r'mock_location'] = null;
    }
    if (this.attestation != null) {
      json[r'attestation'] = this.attestation;
    } else {
      json[r'attestation'] = null;
    }
    return json;
  }

  /// Returns a new [PresenceCapture] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PresenceCapture? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PresenceCapture[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "PresenceCapture[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PresenceCapture(
        kind: PresenceKind.fromJson(json[r'kind'])!,
        lat: mapValueOfType<double>(json, r'lat'),
        lon: mapValueOfType<double>(json, r'lon'),
        accuracyM: mapValueOfType<int>(json, r'accuracy_m'),
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        mockLocation: mapValueOfType<bool>(json, r'mock_location'),
        attestation: mapValueOfType<String>(json, r'attestation'),
      );
    }
    return null;
  }

  static List<PresenceCapture> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PresenceCapture>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PresenceCapture.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PresenceCapture> mapFromJson(dynamic json) {
    final map = <String, PresenceCapture>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PresenceCapture.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PresenceCapture-objects as value to a dart map
  static Map<String, List<PresenceCapture>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PresenceCapture>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PresenceCapture.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'captured_at',
  };
}

