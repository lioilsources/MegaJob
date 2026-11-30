//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProjectCreate {
  /// Returns a new [ProjectCreate] instance.
  ProjectCreate({
    required this.siteId,
    required this.title,
    this.startsOn,
    this.endsOn,
  });

  String siteId;

  String title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? startsOn;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? endsOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProjectCreate &&
    other.siteId == siteId &&
    other.title == title &&
    other.startsOn == startsOn &&
    other.endsOn == endsOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (siteId.hashCode) +
    (title.hashCode) +
    (startsOn == null ? 0 : startsOn!.hashCode) +
    (endsOn == null ? 0 : endsOn!.hashCode);

  @override
  String toString() => 'ProjectCreate[siteId=$siteId, title=$title, startsOn=$startsOn, endsOn=$endsOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'site_id'] = this.siteId;
      json[r'title'] = this.title;
    if (this.startsOn != null) {
      json[r'starts_on'] = _dateFormatter.format(this.startsOn!.toUtc());
    } else {
      json[r'starts_on'] = null;
    }
    if (this.endsOn != null) {
      json[r'ends_on'] = _dateFormatter.format(this.endsOn!.toUtc());
    } else {
      json[r'ends_on'] = null;
    }
    return json;
  }

  /// Returns a new [ProjectCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProjectCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProjectCreate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ProjectCreate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ProjectCreate(
        siteId: mapValueOfType<String>(json, r'site_id')!,
        title: mapValueOfType<String>(json, r'title')!,
        startsOn: mapDateTime(json, r'starts_on', r''),
        endsOn: mapDateTime(json, r'ends_on', r''),
      );
    }
    return null;
  }

  static List<ProjectCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProjectCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProjectCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProjectCreate> mapFromJson(dynamic json) {
    final map = <String, ProjectCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProjectCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProjectCreate-objects as value to a dart map
  static Map<String, List<ProjectCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProjectCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProjectCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'site_id',
    'title',
  };
}

