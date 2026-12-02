//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PresenceEvent {
  /// Returns a new [PresenceEvent] instance.
  PresenceEvent({
    required this.id,
    required this.shiftId,
    required this.kind,
    required this.capturedAt,
    required this.receivedAt,
    this.withinGeofence,
    this.distanceBucket,
    this.accuracyM,
    required this.lateSync,
    required this.mockLocation,
    this.attestationOk,
    required this.shiftStatus,
  });

  String id;

  String shiftId;

  PresenceKind kind;

  DateTime capturedAt;

  DateTime receivedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? withinGeofence;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DistanceBucket? distanceBucket;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? accuracyM;

  bool lateSync;

  bool mockLocation;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? attestationOk;

  ShiftStatus shiftStatus;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PresenceEvent &&
    other.id == id &&
    other.shiftId == shiftId &&
    other.kind == kind &&
    other.capturedAt == capturedAt &&
    other.receivedAt == receivedAt &&
    other.withinGeofence == withinGeofence &&
    other.distanceBucket == distanceBucket &&
    other.accuracyM == accuracyM &&
    other.lateSync == lateSync &&
    other.mockLocation == mockLocation &&
    other.attestationOk == attestationOk &&
    other.shiftStatus == shiftStatus;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (shiftId.hashCode) +
    (kind.hashCode) +
    (capturedAt.hashCode) +
    (receivedAt.hashCode) +
    (withinGeofence == null ? 0 : withinGeofence!.hashCode) +
    (distanceBucket == null ? 0 : distanceBucket!.hashCode) +
    (accuracyM == null ? 0 : accuracyM!.hashCode) +
    (lateSync.hashCode) +
    (mockLocation.hashCode) +
    (attestationOk == null ? 0 : attestationOk!.hashCode) +
    (shiftStatus.hashCode);

  @override
  String toString() => 'PresenceEvent[id=$id, shiftId=$shiftId, kind=$kind, capturedAt=$capturedAt, receivedAt=$receivedAt, withinGeofence=$withinGeofence, distanceBucket=$distanceBucket, accuracyM=$accuracyM, lateSync=$lateSync, mockLocation=$mockLocation, attestationOk=$attestationOk, shiftStatus=$shiftStatus]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'shift_id'] = this.shiftId;
      json[r'kind'] = this.kind;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
      json[r'received_at'] = this.receivedAt.toUtc().toIso8601String();
    if (this.withinGeofence != null) {
      json[r'within_geofence'] = this.withinGeofence;
    } else {
      json[r'within_geofence'] = null;
    }
    if (this.distanceBucket != null) {
      json[r'distance_bucket'] = this.distanceBucket;
    } else {
      json[r'distance_bucket'] = null;
    }
    if (this.accuracyM != null) {
      json[r'accuracy_m'] = this.accuracyM;
    } else {
      json[r'accuracy_m'] = null;
    }
      json[r'late_sync'] = this.lateSync;
      json[r'mock_location'] = this.mockLocation;
    if (this.attestationOk != null) {
      json[r'attestation_ok'] = this.attestationOk;
    } else {
      json[r'attestation_ok'] = null;
    }
      json[r'shift_status'] = this.shiftStatus;
    return json;
  }

  /// Returns a new [PresenceEvent] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PresenceEvent? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "PresenceEvent[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "PresenceEvent[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PresenceEvent(
        id: mapValueOfType<String>(json, r'id')!,
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
        kind: PresenceKind.fromJson(json[r'kind'])!,
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        receivedAt: mapDateTime(json, r'received_at', r'')!,
        withinGeofence: mapValueOfType<bool>(json, r'within_geofence'),
        distanceBucket: DistanceBucket.fromJson(json[r'distance_bucket']),
        accuracyM: mapValueOfType<int>(json, r'accuracy_m'),
        lateSync: mapValueOfType<bool>(json, r'late_sync')!,
        mockLocation: mapValueOfType<bool>(json, r'mock_location')!,
        attestationOk: mapValueOfType<bool>(json, r'attestation_ok'),
        shiftStatus: ShiftStatus.fromJson(json[r'shift_status'])!,
      );
    }
    return null;
  }

  static List<PresenceEvent> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PresenceEvent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PresenceEvent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PresenceEvent> mapFromJson(dynamic json) {
    final map = <String, PresenceEvent>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PresenceEvent.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PresenceEvent-objects as value to a dart map
  static Map<String, List<PresenceEvent>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PresenceEvent>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PresenceEvent.listFromJson(entry.value, growable: growable,);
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
    'late_sync',
    'mock_location',
    'shift_status',
  };
}

