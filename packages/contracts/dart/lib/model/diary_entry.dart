//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DiaryEntry {
  /// Returns a new [DiaryEntry] instance.
  DiaryEntry({
    required this.shiftId,
    required this.plannedDate,
    required this.memberName,
    this.percentDone,
    required this.note,
    required this.material,
    this.tasksDone = const [],
    this.capturedAt,
    this.closedAt,
    required this.photosBefore,
    required this.photosAfter,
    this.voiceNotes = const [],
  });

  String shiftId;

  DateTime plannedDate;

  String memberName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? percentDone;

  String note;

  String material;

  List<String> tasksDone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? capturedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? closedAt;

  int photosBefore;

  int photosAfter;

  List<VoiceNote> voiceNotes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DiaryEntry &&
    other.shiftId == shiftId &&
    other.plannedDate == plannedDate &&
    other.memberName == memberName &&
    other.percentDone == percentDone &&
    other.note == note &&
    other.material == material &&
    _deepEquality.equals(other.tasksDone, tasksDone) &&
    other.capturedAt == capturedAt &&
    other.closedAt == closedAt &&
    other.photosBefore == photosBefore &&
    other.photosAfter == photosAfter &&
    _deepEquality.equals(other.voiceNotes, voiceNotes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (shiftId.hashCode) +
    (plannedDate.hashCode) +
    (memberName.hashCode) +
    (percentDone == null ? 0 : percentDone!.hashCode) +
    (note.hashCode) +
    (material.hashCode) +
    (tasksDone.hashCode) +
    (capturedAt == null ? 0 : capturedAt!.hashCode) +
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (photosBefore.hashCode) +
    (photosAfter.hashCode) +
    (voiceNotes.hashCode);

  @override
  String toString() => 'DiaryEntry[shiftId=$shiftId, plannedDate=$plannedDate, memberName=$memberName, percentDone=$percentDone, note=$note, material=$material, tasksDone=$tasksDone, capturedAt=$capturedAt, closedAt=$closedAt, photosBefore=$photosBefore, photosAfter=$photosAfter, voiceNotes=$voiceNotes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'shift_id'] = this.shiftId;
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate.toUtc());
      json[r'member_name'] = this.memberName;
    if (this.percentDone != null) {
      json[r'percent_done'] = this.percentDone;
    } else {
      json[r'percent_done'] = null;
    }
      json[r'note'] = this.note;
      json[r'material'] = this.material;
      json[r'tasks_done'] = this.tasksDone;
    if (this.capturedAt != null) {
      json[r'captured_at'] = this.capturedAt!.toUtc().toIso8601String();
    } else {
      json[r'captured_at'] = null;
    }
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
      json[r'photos_before'] = this.photosBefore;
      json[r'photos_after'] = this.photosAfter;
      json[r'voice_notes'] = this.voiceNotes;
    return json;
  }

  /// Returns a new [DiaryEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DiaryEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DiaryEntry[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "DiaryEntry[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return DiaryEntry(
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
        plannedDate: mapDateTime(json, r'planned_date', r'')!,
        memberName: mapValueOfType<String>(json, r'member_name')!,
        percentDone: mapValueOfType<int>(json, r'percent_done'),
        note: mapValueOfType<String>(json, r'note')!,
        material: mapValueOfType<String>(json, r'material')!,
        tasksDone: json[r'tasks_done'] is Iterable
            ? (json[r'tasks_done'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        capturedAt: mapDateTime(json, r'captured_at', r''),
        closedAt: mapDateTime(json, r'closed_at', r''),
        photosBefore: mapValueOfType<int>(json, r'photos_before')!,
        photosAfter: mapValueOfType<int>(json, r'photos_after')!,
        voiceNotes: VoiceNote.listFromJson(json[r'voice_notes']),
      );
    }
    return null;
  }

  static List<DiaryEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DiaryEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DiaryEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DiaryEntry> mapFromJson(dynamic json) {
    final map = <String, DiaryEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DiaryEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DiaryEntry-objects as value to a dart map
  static Map<String, List<DiaryEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DiaryEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DiaryEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'shift_id',
    'planned_date',
    'member_name',
    'note',
    'material',
    'tasks_done',
    'photos_before',
    'photos_after',
    'voice_notes',
  };
}

