//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DiaryWrite {
  /// Returns a new [DiaryWrite] instance.
  DiaryWrite({
    this.percentDone,
    this.note,
    this.material,
    this.tasksDone = const [],
    required this.capturedAt,
    this.close,
  });

  /// Minimum value: 0
  /// Maximum value: 100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? percentDone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? note;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? material;

  List<String> tasksDone;

  DateTime capturedAt;

  /// Close the entry; needs two photos before, two after and the percent done (A7).
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? close;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DiaryWrite &&
    other.percentDone == percentDone &&
    other.note == note &&
    other.material == material &&
    _deepEquality.equals(other.tasksDone, tasksDone) &&
    other.capturedAt == capturedAt &&
    other.close == close;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (percentDone == null ? 0 : percentDone!.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (material == null ? 0 : material!.hashCode) +
    (tasksDone.hashCode) +
    (capturedAt.hashCode) +
    (close == null ? 0 : close!.hashCode);

  @override
  String toString() => 'DiaryWrite[percentDone=$percentDone, note=$note, material=$material, tasksDone=$tasksDone, capturedAt=$capturedAt, close=$close]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.percentDone != null) {
      json[r'percent_done'] = this.percentDone;
    } else {
      json[r'percent_done'] = null;
    }
    if (this.note != null) {
      json[r'note'] = this.note;
    } else {
      json[r'note'] = null;
    }
    if (this.material != null) {
      json[r'material'] = this.material;
    } else {
      json[r'material'] = null;
    }
      json[r'tasks_done'] = this.tasksDone;
      json[r'captured_at'] = this.capturedAt.toUtc().toIso8601String();
    if (this.close != null) {
      json[r'close'] = this.close;
    } else {
      json[r'close'] = null;
    }
    return json;
  }

  /// Returns a new [DiaryWrite] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DiaryWrite? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "DiaryWrite[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "DiaryWrite[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return DiaryWrite(
        percentDone: mapValueOfType<int>(json, r'percent_done'),
        note: mapValueOfType<String>(json, r'note'),
        material: mapValueOfType<String>(json, r'material'),
        tasksDone: json[r'tasks_done'] is Iterable
            ? (json[r'tasks_done'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        capturedAt: mapDateTime(json, r'captured_at', r'')!,
        close: mapValueOfType<bool>(json, r'close'),
      );
    }
    return null;
  }

  static List<DiaryWrite> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DiaryWrite>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DiaryWrite.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DiaryWrite> mapFromJson(dynamic json) {
    final map = <String, DiaryWrite>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DiaryWrite.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DiaryWrite-objects as value to a dart map
  static Map<String, List<DiaryWrite>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DiaryWrite>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DiaryWrite.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'captured_at',
  };
}

