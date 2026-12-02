//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomerPhoto {
  /// Returns a new [CustomerPhoto] instance.
  CustomerPhoto({
    required this.id,
    required this.kind,
    required this.capturedAt,
  });

  String id;

  MediaKind kind;

  DateTime capturedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerPhoto &&
    other.id == id &&
    other.kind == kind &&
    other.capturedAt == capturedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (capturedAt.hashCode);

  @override
  String toString() => 'CustomerPhoto[id=$id, kind=$kind, capturedAt=$capturedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [CustomerPhoto] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerPhoto? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CustomerPhoto[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CustomerPhoto[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CustomerPhoto(
        id: mapValueOfType<String>(json, r'id')!,
        kind: MediaKind.fromJson(json[r'kind'])!,
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
      );
    }
    return null;
  }

  static List<CustomerPhoto> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerPhoto>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerPhoto.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerPhoto> mapFromJson(dynamic json) {
    final map = <String, CustomerPhoto>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerPhoto.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerPhoto-objects as value to a dart map
  static Map<String, List<CustomerPhoto>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerPhoto>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerPhoto.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'captured_at',
  };
}

