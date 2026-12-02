//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Media {
  /// Returns a new [Media] instance.
  Media({
    required this.id,
    required this.shiftId,
    required this.kind,
    required this.capturedAt,
    required this.receivedAt,
    required this.sha256,
    required this.phash,
    required this.width,
    required this.height,
    required this.bytes,
    required this.lateSync,
  });

  String id;

  String shiftId;

  MediaKind kind;

  DateTime capturedAt;

  DateTime receivedAt;

  /// Hex digest of the stored bytes.
  String sha256;

  /// 64-bit perceptual (difference) hash, 16 hex digits.
  String phash;

  int width;

  int height;

  int bytes;

  bool lateSync;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Media &&
    other.id == id &&
    other.shiftId == shiftId &&
    other.kind == kind &&
    other.capturedAt == capturedAt &&
    other.receivedAt == receivedAt &&
    other.sha256 == sha256 &&
    other.phash == phash &&
    other.width == width &&
    other.height == height &&
    other.bytes == bytes &&
    other.lateSync == lateSync;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (shiftId.hashCode) +
    (kind.hashCode) +
    (capturedAt.hashCode) +
    (receivedAt.hashCode) +
    (sha256.hashCode) +
    (phash.hashCode) +
    (width.hashCode) +
    (height.hashCode) +
    (bytes.hashCode) +
    (lateSync.hashCode);

  @override
  String toString() => 'Media[id=$id, shiftId=$shiftId, kind=$kind, capturedAt=$capturedAt, receivedAt=$receivedAt, sha256=$sha256, phash=$phash, width=$width, height=$height, bytes=$bytes, lateSync=$lateSync]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'shift_id'] = this.shiftId;
      json[r'kind'] = this.kind;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
      json[r'received_at'] = this.receivedAt.toUtc().toIso8601String();
      json[r'sha256'] = this.sha256;
      json[r'phash'] = this.phash;
      json[r'width'] = this.width;
      json[r'height'] = this.height;
      json[r'bytes'] = this.bytes;
      json[r'late_sync'] = this.lateSync;
    return json;
  }

  /// Returns a new [Media] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Media? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Media[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Media[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Media(
        id: mapValueOfType<String>(json, r'id')!,
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
        kind: MediaKind.fromJson(json[r'kind'])!,
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        receivedAt: mapDateTime(json, r'received_at', r'')!,
        sha256: mapValueOfType<String>(json, r'sha256')!,
        phash: mapValueOfType<String>(json, r'phash')!,
        width: mapValueOfType<int>(json, r'width')!,
        height: mapValueOfType<int>(json, r'height')!,
        bytes: mapValueOfType<int>(json, r'bytes')!,
        lateSync: mapValueOfType<bool>(json, r'late_sync')!,
      );
    }
    return null;
  }

  static List<Media> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Media>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Media.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Media> mapFromJson(dynamic json) {
    final map = <String, Media>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Media.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Media-objects as value to a dart map
  static Map<String, List<Media>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Media>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Media.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'shift_id',
    'kind',
    'captured_at',
    'received_at',
    'sha256',
    'phash',
    'width',
    'height',
    'bytes',
    'late_sync',
  };
}

