//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PrivacyPatch {
  /// Returns a new [PrivacyPatch] instance.
  PrivacyPatch({
    this.busyVisibleToMyCoordinators,
    this.shareAvailabilityNetwork,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? busyVisibleToMyCoordinators;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? shareAvailabilityNetwork;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PrivacyPatch &&
    other.busyVisibleToMyCoordinators == busyVisibleToMyCoordinators &&
    other.shareAvailabilityNetwork == shareAvailabilityNetwork;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (busyVisibleToMyCoordinators == null ? 0 : busyVisibleToMyCoordinators!.hashCode) +
    (shareAvailabilityNetwork == null ? 0 : shareAvailabilityNetwork!.hashCode);

  @override
  String toString() => 'PrivacyPatch[busyVisibleToMyCoordinators=$busyVisibleToMyCoordinators, shareAvailabilityNetwork=$shareAvailabilityNetwork]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.busyVisibleToMyCoordinators != null) {
      json[r'busy_visible_to_my_coordinators'] = this.busyVisibleToMyCoordinators;
    } else {
      json[r'busy_visible_to_my_coordinators'] = null;
    }
    if (this.shareAvailabilityNetwork != null) {
      json[r'share_availability_network'] = this.shareAvailabilityNetwork;
    } else {
      json[r'share_availability_network'] = null;
    }
    return json;
  }

  /// Returns a new [PrivacyPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PrivacyPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PrivacyPatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "PrivacyPatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PrivacyPatch(
        busyVisibleToMyCoordinators: mapValueOfType<bool>(json, r'busy_visible_to_my_coordinators'),
        shareAvailabilityNetwork: mapValueOfType<bool>(json, r'share_availability_network'),
      );
    }
    return null;
  }

  static List<PrivacyPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PrivacyPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PrivacyPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PrivacyPatch> mapFromJson(dynamic json) {
    final map = <String, PrivacyPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PrivacyPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PrivacyPatch-objects as value to a dart map
  static Map<String, List<PrivacyPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PrivacyPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PrivacyPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

