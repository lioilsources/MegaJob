//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ContactNotify {
  /// Returns a new [ContactNotify] instance.
  ContactNotify({
    required this.presence,
    required this.dailySummary,
    required this.approvals,
  });

  /// Arrivals and departures on site.
  bool presence;

  bool dailySummary;

  /// Decisions that wait for the customer.
  bool approvals;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContactNotify &&
    other.presence == presence &&
    other.dailySummary == dailySummary &&
    other.approvals == approvals;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (presence.hashCode) +
    (dailySummary.hashCode) +
    (approvals.hashCode);

  @override
  String toString() => 'ContactNotify[presence=$presence, dailySummary=$dailySummary, approvals=$approvals]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'presence'] = this.presence;
      json[r'daily_summary'] = this.dailySummary;
      json[r'approvals'] = this.approvals;
    return json;
  }

  /// Returns a new [ContactNotify] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ContactNotify? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "ContactNotify[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "ContactNotify[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ContactNotify(
        presence: mapValueOfType<bool>(json, r'presence')!,
        dailySummary: mapValueOfType<bool>(json, r'daily_summary')!,
        approvals: mapValueOfType<bool>(json, r'approvals')!,
      );
    }
    return null;
  }

  static List<ContactNotify> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContactNotify>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContactNotify.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContactNotify> mapFromJson(dynamic json) {
    final map = <String, ContactNotify>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ContactNotify.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContactNotify-objects as value to a dart map
  static Map<String, List<ContactNotify>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContactNotify>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContactNotify.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'presence',
    'daily_summary',
    'approvals',
  };
}

