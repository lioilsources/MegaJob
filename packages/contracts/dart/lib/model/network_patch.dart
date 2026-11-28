//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NetworkPatch {
  /// Returns a new [NetworkPatch] instance.
  NetworkPatch({
    this.status,
    this.privateNote,
    this.privateRating,
    this.tradeTags = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  NetworkStatus? status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? privateNote;

  /// 1 to 5; 0 clears the rating.
  ///
  /// Minimum value: 0
  /// Maximum value: 5
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? privateRating;

  List<String> tradeTags;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NetworkPatch &&
    other.status == status &&
    other.privateNote == privateNote &&
    other.privateRating == privateRating &&
    _deepEquality.equals(other.tradeTags, tradeTags);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status == null ? 0 : status!.hashCode) +
    (privateNote == null ? 0 : privateNote!.hashCode) +
    (privateRating == null ? 0 : privateRating!.hashCode) +
    (tradeTags.hashCode);

  @override
  String toString() => 'NetworkPatch[status=$status, privateNote=$privateNote, privateRating=$privateRating, tradeTags=$tradeTags]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.privateNote != null) {
      json[r'private_note'] = this.privateNote;
    } else {
      json[r'private_note'] = null;
    }
    if (this.privateRating != null) {
      json[r'private_rating'] = this.privateRating;
    } else {
      json[r'private_rating'] = null;
    }
      json[r'trade_tags'] = this.tradeTags;
    return json;
  }

  /// Returns a new [NetworkPatch] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NetworkPatch? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NetworkPatch[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "NetworkPatch[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return NetworkPatch(
        status: NetworkStatus.fromJson(json[r'status']),
        privateNote: mapValueOfType<String>(json, r'private_note'),
        privateRating: mapValueOfType<int>(json, r'private_rating'),
        tradeTags: json[r'trade_tags'] is Iterable
            ? (json[r'trade_tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<NetworkPatch> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NetworkPatch>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NetworkPatch.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NetworkPatch> mapFromJson(dynamic json) {
    final map = <String, NetworkPatch>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NetworkPatch.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NetworkPatch-objects as value to a dart map
  static Map<String, List<NetworkPatch>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NetworkPatch>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NetworkPatch.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

