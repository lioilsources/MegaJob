//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NetworkEntry {
  /// Returns a new [NetworkEntry] instance.
  NetworkEntry({
    required this.providerId,
    required this.name,
    required this.phone,
    this.email,
    this.ico,
    required this.status,
    required this.privateNote,
    this.privateRating,
    this.tradeTags = const [],
    required this.addedAt,
  });

  String providerId;

  /// Name of the craftsman (lead of the crew) or the firm.
  String name;

  /// Empty when the craftsman signs in by e-mail only.
  String phone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ico;

  NetworkStatus status;

  /// Visible only inside this workspace (B1).
  String privateNote;

  /// Minimum value: 1
  /// Maximum value: 5
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? privateRating;

  List<String> tradeTags;

  DateTime addedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NetworkEntry &&
    other.providerId == providerId &&
    other.name == name &&
    other.phone == phone &&
    other.email == email &&
    other.ico == ico &&
    other.status == status &&
    other.privateNote == privateNote &&
    other.privateRating == privateRating &&
    _deepEquality.equals(other.tradeTags, tradeTags) &&
    other.addedAt == addedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (providerId.hashCode) +
    (name.hashCode) +
    (phone.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (ico == null ? 0 : ico!.hashCode) +
    (status.hashCode) +
    (privateNote.hashCode) +
    (privateRating == null ? 0 : privateRating!.hashCode) +
    (tradeTags.hashCode) +
    (addedAt.hashCode);

  @override
  String toString() => 'NetworkEntry[providerId=$providerId, name=$name, phone=$phone, email=$email, ico=$ico, status=$status, privateNote=$privateNote, privateRating=$privateRating, tradeTags=$tradeTags, addedAt=$addedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'provider_id'] = this.providerId;
      json[r'name'] = this.name;
      json[r'phone'] = this.phone;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.ico != null) {
      json[r'ico'] = this.ico;
    } else {
      json[r'ico'] = null;
    }
      json[r'status'] = this.status;
      json[r'private_note'] = this.privateNote;
    if (this.privateRating != null) {
      json[r'private_rating'] = this.privateRating;
    } else {
      json[r'private_rating'] = null;
    }
      json[r'trade_tags'] = this.tradeTags;
      json[r'added_at'] = this.addedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [NetworkEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NetworkEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "NetworkEntry[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "NetworkEntry[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return NetworkEntry(
        providerId: mapValueOfType<String>(json, r'provider_id')!,
        name: mapValueOfType<String>(json, r'name')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        email: mapValueOfType<String>(json, r'email'),
        ico: mapValueOfType<String>(json, r'ico'),
        status: NetworkStatus.fromJson(json[r'status'])!,
        privateNote: mapValueOfType<String>(json, r'private_note')!,
        privateRating: mapValueOfType<int>(json, r'private_rating'),
        tradeTags: json[r'trade_tags'] is Iterable
            ? (json[r'trade_tags'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        addedAt: mapDateTime(json, r'added_at', r'')!,
      );
    }
    return null;
  }

  static List<NetworkEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NetworkEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NetworkEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NetworkEntry> mapFromJson(dynamic json) {
    final map = <String, NetworkEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NetworkEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NetworkEntry-objects as value to a dart map
  static Map<String, List<NetworkEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NetworkEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NetworkEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'provider_id',
    'name',
    'phone',
    'status',
    'private_note',
    'trade_tags',
    'added_at',
  };
}

