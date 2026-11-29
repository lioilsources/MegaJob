//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SitePatch {
  /// Returns a new [SitePatch] instance.
  SitePatch({
    this.geofenceRadiusM,
    this.accessNote,
    this.buildingNote,
  });

  /// Minimum value: 30
  /// Maximum value: 2000
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? geofenceRadiusM;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? accessNote;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? buildingNote;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SitePatch &&
    other.geofenceRadiusM == geofenceRadiusM &&
    other.accessNote == accessNote &&
    other.buildingNote == buildingNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (geofenceRadiusM == null ? 0 : geofenceRadiusM!.hashCode) +
    (accessNote == null ? 0 : accessNote!.hashCode) +
    (buildingNote == null ? 0 : buildingNote!.hashCode);

  @override
  String toString() => 'SitePatch[geofenceRadiusM=$geofenceRadiusM, accessNote=$accessNote, buildingNote=$buildingNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.geofenceRadiusM != null) {
      json[r'geofence_radius_m'] = this.geofenceRadiusM;
    } else {
      json[r'geofence_radius_m'] = null;
    }
    if (this.accessNote != null) {
      json[r'access_note'] = this.accessNote;
    } else {
      json[r'access_note'] = null;
    }
    if (this.buildingNote != null) {
      json[r'building_note'] = this.buildingNote;
    } else {
      json[r'building_note'] = null;
    }
    return json;
  }

  /// Returns a new [SitePatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SitePatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SitePatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SitePatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SitePatch(
        geofenceRadiusM: mapValueOfType<int>(json, r'geofence_radius_m'),
        accessNote: mapValueOfType<String>(json, r'access_note'),
        buildingNote: mapValueOfType<String>(json, r'building_note'),
      );
    }
    return null;
  }

  static List<SitePatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SitePatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SitePatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SitePatch> mapFromJson(dynamic json) {
    final map = <String, SitePatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SitePatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SitePatch-objects as value to a dart map
  static Map<String, List<SitePatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SitePatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SitePatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

