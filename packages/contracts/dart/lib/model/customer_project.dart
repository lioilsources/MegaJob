//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomerProject {
  /// Returns a new [CustomerProject] instance.
  CustomerProject({
    required this.id,
    required this.title,
    required this.status,
    required this.addressText,
    this.startsOn,
    this.endsOn,
    required this.myRole,
  });

  String id;

  String title;

  ProjectStatus status;

  String addressText;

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

  ContactRole myRole;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerProject &&
    other.id == id &&
    other.title == title &&
    other.status == status &&
    other.addressText == addressText &&
    other.startsOn == startsOn &&
    other.endsOn == endsOn &&
    other.myRole == myRole;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (status.hashCode) +
    (addressText.hashCode) +
    (startsOn == null ? 0 : startsOn!.hashCode) +
    (endsOn == null ? 0 : endsOn!.hashCode) +
    (myRole.hashCode);

  @override
  String toString() => 'CustomerProject[id=$id, title=$title, status=$status, addressText=$addressText, startsOn=$startsOn, endsOn=$endsOn, myRole=$myRole]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'status'] = this.status;
      json[r'address_text'] = this.addressText;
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
      json[r'my_role'] = this.myRole;
    return json;
  }

  /// Returns a new [CustomerProject] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerProject? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CustomerProject[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CustomerProject[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CustomerProject(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        status: ProjectStatus.fromJson(json[r'status'])!,
        addressText: mapValueOfType<String>(json, r'address_text')!,
        startsOn: mapDateTime(json, r'starts_on', r''),
        endsOn: mapDateTime(json, r'ends_on', r''),
        myRole: ContactRole.fromJson(json[r'my_role'])!,
      );
    }
    return null;
  }

  static List<CustomerProject> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerProject>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerProject.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerProject> mapFromJson(dynamic json) {
    final map = <String, CustomerProject>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerProject.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerProject-objects as value to a dart map
  static Map<String, List<CustomerProject>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerProject>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerProject.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'status',
    'address_text',
    'my_role',
  };
}

