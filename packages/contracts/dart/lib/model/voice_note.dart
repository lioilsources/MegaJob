//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class VoiceNote {
  /// Returns a new [VoiceNote] instance.
  VoiceNote({
    required this.id,
    required this.shiftId,
    required this.capturedAt,
    required this.receivedAt,
    this.durationMs,
    required this.bytes,
    required this.lateSync,
    required this.transcriptStatus,
    this.transcript,
  });

  String id;

  String shiftId;

  DateTime capturedAt;

  DateTime receivedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? durationMs;

  int bytes;

  bool lateSync;

  TranscriptStatus transcriptStatus;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? transcript;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VoiceNote &&
    other.id == id &&
    other.shiftId == shiftId &&
    other.capturedAt == capturedAt &&
    other.receivedAt == receivedAt &&
    other.durationMs == durationMs &&
    other.bytes == bytes &&
    other.lateSync == lateSync &&
    other.transcriptStatus == transcriptStatus &&
    other.transcript == transcript;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (shiftId.hashCode) +
    (capturedAt.hashCode) +
    (receivedAt.hashCode) +
    (durationMs == null ? 0 : durationMs!.hashCode) +
    (bytes.hashCode) +
    (lateSync.hashCode) +
    (transcriptStatus.hashCode) +
    (transcript == null ? 0 : transcript!.hashCode);

  @override
  String toString() => 'VoiceNote[id=$id, shiftId=$shiftId, capturedAt=$capturedAt, receivedAt=$receivedAt, durationMs=$durationMs, bytes=$bytes, lateSync=$lateSync, transcriptStatus=$transcriptStatus, transcript=$transcript]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'shift_id'] = this.shiftId;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
      json[r'received_at'] = this.receivedAt.toUtc().toIso8601String();
    if (this.durationMs != null) {
      json[r'duration_ms'] = this.durationMs;
    } else {
      json[r'duration_ms'] = null;
    }
      json[r'bytes'] = this.bytes;
      json[r'late_sync'] = this.lateSync;
      json[r'transcript_status'] = this.transcriptStatus;
    if (this.transcript != null) {
      json[r'transcript'] = this.transcript;
    } else {
      json[r'transcript'] = null;
    }
    return json;
  }

  /// Returns a new [VoiceNote] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VoiceNote? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "VoiceNote[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "VoiceNote[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return VoiceNote(
        id: mapValueOfType<String>(json, r'id')!,
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        receivedAt: mapDateTime(json, r'received_at', r'')!,
        durationMs: mapValueOfType<int>(json, r'duration_ms'),
        bytes: mapValueOfType<int>(json, r'bytes')!,
        lateSync: mapValueOfType<bool>(json, r'late_sync')!,
        transcriptStatus: TranscriptStatus.fromJson(json[r'transcript_status'])!,
        transcript: mapValueOfType<String>(json, r'transcript'),
      );
    }
    return null;
  }

  static List<VoiceNote> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VoiceNote>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VoiceNote.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VoiceNote> mapFromJson(dynamic json) {
    final map = <String, VoiceNote>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VoiceNote.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VoiceNote-objects as value to a dart map
  static Map<String, List<VoiceNote>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VoiceNote>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VoiceNote.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'shift_id',
    'captured_at',
    'received_at',
    'bytes',
    'late_sync',
    'transcript_status',
  };
}

