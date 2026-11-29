//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Privacy {
  /// Returns a new [Privacy] instance.
  Privacy({
    required this.busyVisibleToMyCoordinators,
    required this.shareAvailabilityNetwork,
  });

  /// Coordinators see \"busy\" (never where or for whom) at times of other work.
  bool busyVisibleToMyCoordinators;

  bool shareAvailabilityNetwork;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Privacy &&
    other.busyVisibleToMyCoordinators == busyVisibleToMyCoordinators &&
    other.shareAvailabilityNetwork == shareAvailabilityNetwork;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (busyVisibleToMyCoordinators.hashCode) +
    (shareAvailabilityNetwork.hashCode);

  @override
  String toString() => 'Privacy[busyVisibleToMyCoordinators=$busyVisibleToMyCoordinators, shareAvailabilityNetwork=$shareAvailabilityNetwork]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'busy_visible_to_my_coordinators'] = this.busyVisibleToMyCoordinators;
      json[r'share_availability_network'] = this.shareAvailabilityNetwork;
    return json;
  }

  /// Returns a new [Privacy] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Privacy? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Privacy[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Privacy[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Privacy(
        busyVisibleToMyCoordinators: mapValueOfType<bool>(json, r'busy_visible_to_my_coordinators')!,
        shareAvailabilityNetwork: mapValueOfType<bool>(json, r'share_availability_network')!,
      );
    }
    return null;
  }

  static List<Privacy> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Privacy>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Privacy.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Privacy> mapFromJson(dynamic json) {
    final map = <String, Privacy>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Privacy.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Privacy-objects as value to a dart map
  static Map<String, List<Privacy>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Privacy>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Privacy.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'busy_visible_to_my_coordinators',
    'share_availability_network',
  };
}

