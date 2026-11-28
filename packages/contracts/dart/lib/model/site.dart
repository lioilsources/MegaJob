//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Site {
  /// Returns a new [Site] instance.
  Site({
    required this.id,
    required this.addressText,
    this.ruianId,
    required this.lat,
    required this.lon,
    required this.geofenceRadiusM,
    required this.accessNote,
    required this.buildingNote,
  });

  String id;

  String addressText;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? ruianId;

  double lat;

  double lon;

  int geofenceRadiusM;

  String accessNote;

  String buildingNote;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Site &&
    other.id == id &&
    other.addressText == addressText &&
    other.ruianId == ruianId &&
    other.lat == lat &&
    other.lon == lon &&
    other.geofenceRadiusM == geofenceRadiusM &&
    other.accessNote == accessNote &&
    other.buildingNote == buildingNote;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (addressText.hashCode) +
    (ruianId == null ? 0 : ruianId!.hashCode) +
    (lat.hashCode) +
    (lon.hashCode) +
    (geofenceRadiusM.hashCode) +
    (accessNote.hashCode) +
    (buildingNote.hashCode);

  @override
  String toString() => 'Site[id=$id, addressText=$addressText, ruianId=$ruianId, lat=$lat, lon=$lon, geofenceRadiusM=$geofenceRadiusM, accessNote=$accessNote, buildingNote=$buildingNote]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'address_text'] = this.addressText;
    if (this.ruianId != null) {
      json[r'ruian_id'] = this.ruianId;
    } else {
      json[r'ruian_id'] = null;
    }
      json[r'lat'] = this.lat;
      json[r'lon'] = this.lon;
      json[r'geofence_radius_m'] = this.geofenceRadiusM;
      json[r'access_note'] = this.accessNote;
      json[r'building_note'] = this.buildingNote;
    return json;
  }

  /// Returns a new [Site] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Site? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Site[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Site[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Site(
        id: mapValueOfType<String>(json, r'id')!,
        addressText: mapValueOfType<String>(json, r'address_text')!,
        ruianId: mapValueOfType<int>(json, r'ruian_id'),
        lat: mapValueOfType<double>(json, r'lat')!,
        lon: mapValueOfType<double>(json, r'lon')!,
        geofenceRadiusM: mapValueOfType<int>(json, r'geofence_radius_m')!,
        accessNote: mapValueOfType<String>(json, r'access_note')!,
        buildingNote: mapValueOfType<String>(json, r'building_note')!,
      );
    }
    return null;
  }

  static List<Site> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Site>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Site.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Site> mapFromJson(dynamic json) {
    final map = <String, Site>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Site.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Site-objects as value to a dart map
  static Map<String, List<Site>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Site>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Site.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'address_text',
    'lat',
    'lon',
    'geofence_radius_m',
    'access_note',
    'building_note',
  };
}

