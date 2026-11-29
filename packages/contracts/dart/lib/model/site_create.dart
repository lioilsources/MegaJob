//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SiteCreate {
  /// Returns a new [SiteCreate] instance.
  SiteCreate({
    this.ruianId,
    this.addressText,
    this.lat,
    this.lon,
    this.geofenceRadiusM,
    this.accessNote,
    this.buildingNote,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? ruianId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? addressText;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  double? lat;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  double? lon;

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
  bool operator ==(Object other) => identical(this, other) || other is SiteCreate &&
    other.ruianId == ruianId &&
    other.addressText == addressText &&
    other.lat == lat &&
    other.lon == lon &&
    other.geofenceRadiusM == geofenceRadiusM &&
    other.accessNote == accessNote &&
    other.buildingNote == buildingNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ruianId == null ? 0 : ruianId!.hashCode) +
    (addressText == null ? 0 : addressText!.hashCode) +
    (lat == null ? 0 : lat!.hashCode) +
    (lon == null ? 0 : lon!.hashCode) +
    (geofenceRadiusM == null ? 0 : geofenceRadiusM!.hashCode) +
    (accessNote == null ? 0 : accessNote!.hashCode) +
    (buildingNote == null ? 0 : buildingNote!.hashCode);

  @override
  String toString() => 'SiteCreate[ruianId=$ruianId, addressText=$addressText, lat=$lat, lon=$lon, geofenceRadiusM=$geofenceRadiusM, accessNote=$accessNote, buildingNote=$buildingNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.ruianId != null) {
      json[r'ruian_id'] = this.ruianId;
    } else {
      json[r'ruian_id'] = null;
    }
    if (this.addressText != null) {
      json[r'address_text'] = this.addressText;
    } else {
      json[r'address_text'] = null;
    }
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

  /// Returns a new [SiteCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SiteCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SiteCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SiteCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SiteCreate(
        ruianId: mapValueOfType<int>(json, r'ruian_id'),
        addressText: mapValueOfType<String>(json, r'address_text'),
        lat: mapValueOfType<double>(json, r'lat'),
        lon: mapValueOfType<double>(json, r'lon'),
        geofenceRadiusM: mapValueOfType<int>(json, r'geofence_radius_m'),
        accessNote: mapValueOfType<String>(json, r'access_note'),
        buildingNote: mapValueOfType<String>(json, r'building_note'),
      );
    }
    return null;
  }

  static List<SiteCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SiteCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SiteCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SiteCreate> mapFromJson(dynamic json) {
    final map = <String, SiteCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SiteCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SiteCreate-objects as value to a dart map
  static Map<String, List<SiteCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SiteCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SiteCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

