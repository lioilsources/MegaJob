//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Project {
  /// Returns a new [Project] instance.
  Project({
    required this.id,
    required this.siteId,
    required this.addressText,
    required this.title,
    required this.status,
    this.startsOn,
    this.endsOn,
    required this.contacts,
    required this.createdAt,
  });

  String id;

  String siteId;

  String addressText;

  String title;

  ProjectStatus status;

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

  /// Number of customer contacts.
  int contacts;

  DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Project &&
    other.id == id &&
    other.siteId == siteId &&
    other.addressText == addressText &&
    other.title == title &&
    other.status == status &&
    other.startsOn == startsOn &&
    other.endsOn == endsOn &&
    other.contacts == contacts &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (siteId.hashCode) +
    (addressText.hashCode) +
    (title.hashCode) +
    (status.hashCode) +
    (startsOn == null ? 0 : startsOn!.hashCode) +
    (endsOn == null ? 0 : endsOn!.hashCode) +
    (contacts.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'Project[id=$id, siteId=$siteId, addressText=$addressText, title=$title, status=$status, startsOn=$startsOn, endsOn=$endsOn, contacts=$contacts, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'site_id'] = this.siteId;
      json[r'address_text'] = this.addressText;
      json[r'title'] = this.title;
      json[r'status'] = this.status;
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
      json[r'contacts'] = this.contacts;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [Project] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Project? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Project[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Project[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Project(
        id: mapValueOfType<String>(json, r'id')!,
        siteId: mapValueOfType<String>(json, r'site_id')!,
        addressText: mapValueOfType<String>(json, r'address_text')!,
        title: mapValueOfType<String>(json, r'title')!,
        status: ProjectStatus.fromJson(json[r'status'])!,
        startsOn: mapDateTime(json, r'starts_on', r''),
        endsOn: mapDateTime(json, r'ends_on', r''),
        contacts: mapValueOfType<int>(json, r'contacts')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
      );
    }
    return null;
  }

  static List<Project> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Project>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Project.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Project> mapFromJson(dynamic json) {
    final map = <String, Project>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Project.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Project-objects as value to a dart map
  static Map<String, List<Project>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Project>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Project.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'site_id',
    'address_text',
    'title',
    'status',
    'contacts',
    'created_at',
  };
}

