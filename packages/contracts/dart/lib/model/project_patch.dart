//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProjectPatch {
  /// Returns a new [ProjectPatch] instance.
  ProjectPatch({
    this.siteId,
    this.title,
    this.status,
    this.startsOn,
    this.endsOn,
    this.clearDates,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? siteId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  ProjectStatus? status;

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

  /// Remove both dates.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? clearDates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProjectPatch &&
    other.siteId == siteId &&
    other.title == title &&
    other.status == status &&
    other.startsOn == startsOn &&
    other.endsOn == endsOn &&
    other.clearDates == clearDates;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (siteId == null ? 0 : siteId!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (startsOn == null ? 0 : startsOn!.hashCode) +
    (endsOn == null ? 0 : endsOn!.hashCode) +
    (clearDates == null ? 0 : clearDates!.hashCode);

  @override
  String toString() => 'ProjectPatch[siteId=$siteId, title=$title, status=$status, startsOn=$startsOn, endsOn=$endsOn, clearDates=$clearDates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.siteId != null) {
      json[r'site_id'] = this.siteId;
    } else {
      json[r'site_id'] = null;
    }
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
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
    if (this.clearDates != null) {
      json[r'clear_dates'] = this.clearDates;
    } else {
      json[r'clear_dates'] = null;
    }
    return json;
  }

  /// Returns a new [ProjectPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProjectPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ProjectPatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ProjectPatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ProjectPatch(
        siteId: mapValueOfType<String>(json, r'site_id'),
        title: mapValueOfType<String>(json, r'title'),
        status: ProjectStatus.fromJson(json[r'status']),
        startsOn: mapDateTime(json, r'starts_on', r''),
        endsOn: mapDateTime(json, r'ends_on', r''),
        clearDates: mapValueOfType<bool>(json, r'clear_dates'),
      );
    }
    return null;
  }

  static List<ProjectPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProjectPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProjectPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProjectPatch> mapFromJson(dynamic json) {
    final map = <String, ProjectPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProjectPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProjectPatch-objects as value to a dart map
  static Map<String, List<ProjectPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProjectPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProjectPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

