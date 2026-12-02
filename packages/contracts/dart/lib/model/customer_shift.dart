//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomerShift {
  /// Returns a new [CustomerShift] instance.
  CustomerShift({
    required this.id,
    required this.plannedDate,
    required this.windowStart,
    required this.windowEnd,
    required this.memberName,
    this.nodeTitle,
    required this.status,
    this.checkInAt,
    this.checkInVerified,
    this.checkOutAt,
    this.percentDone,
    this.note,
    this.tasksDone = const [],
    this.diaryClosed,
    this.photos = const [],
    this.transcripts = const [],
  });

  String id;

  DateTime plannedDate;

  String windowStart;

  String windowEnd;

  String memberName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? nodeTitle;

  ShiftStatus status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? checkInAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? checkInVerified;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? checkOutAt;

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

  List<String> tasksDone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? diaryClosed;

  List<CustomerPhoto> photos;

  /// Transcribed voice notes of the shift.
  List<String> transcripts;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerShift &&
    other.id == id &&
    other.plannedDate == plannedDate &&
    other.windowStart == windowStart &&
    other.windowEnd == windowEnd &&
    other.memberName == memberName &&
    other.nodeTitle == nodeTitle &&
    other.status == status &&
    other.checkInAt == checkInAt &&
    other.checkInVerified == checkInVerified &&
    other.checkOutAt == checkOutAt &&
    other.percentDone == percentDone &&
    other.note == note &&
    _deepEquality.equals(other.tasksDone, tasksDone) &&
    other.diaryClosed == diaryClosed &&
    _deepEquality.equals(other.photos, photos) &&
    _deepEquality.equals(other.transcripts, transcripts);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (plannedDate.hashCode) +
    (windowStart.hashCode) +
    (windowEnd.hashCode) +
    (memberName.hashCode) +
    (nodeTitle == null ? 0 : nodeTitle!.hashCode) +
    (status.hashCode) +
    (checkInAt == null ? 0 : checkInAt!.hashCode) +
    (checkInVerified == null ? 0 : checkInVerified!.hashCode) +
    (checkOutAt == null ? 0 : checkOutAt!.hashCode) +
    (percentDone == null ? 0 : percentDone!.hashCode) +
    (note == null ? 0 : note!.hashCode) +
    (tasksDone.hashCode) +
    (diaryClosed == null ? 0 : diaryClosed!.hashCode) +
    (photos.hashCode) +
    (transcripts.hashCode);

  @override
  String toString() => 'CustomerShift[id=$id, plannedDate=$plannedDate, windowStart=$windowStart, windowEnd=$windowEnd, memberName=$memberName, nodeTitle=$nodeTitle, status=$status, checkInAt=$checkInAt, checkInVerified=$checkInVerified, checkOutAt=$checkOutAt, percentDone=$percentDone, note=$note, tasksDone=$tasksDone, diaryClosed=$diaryClosed, photos=$photos, transcripts=$transcripts]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'planned_date'] = _dateFormatter.format(this.plannedDate.toUtc());
      json[r'window_start'] = this.windowStart;
      json[r'window_end'] = this.windowEnd;
      json[r'member_name'] = this.memberName;
    if (this.nodeTitle != null) {
      json[r'node_title'] = this.nodeTitle;
    } else {
      json[r'node_title'] = null;
    }
      json[r'status'] = this.status;
    if (this.checkInAt != null) {
      json[r'check_in_at'] = this.checkInAt!.toUtc().toIso8601String();
    } else {
      json[r'check_in_at'] = null;
    }
    if (this.checkInVerified != null) {
      json[r'check_in_verified'] = this.checkInVerified;
    } else {
      json[r'check_in_verified'] = null;
    }
    if (this.checkOutAt != null) {
      json[r'check_out_at'] = this.checkOutAt!.toUtc().toIso8601String();
    } else {
      json[r'check_out_at'] = null;
    }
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
      json[r'tasks_done'] = this.tasksDone;
    if (this.diaryClosed != null) {
      json[r'diary_closed'] = this.diaryClosed;
    } else {
      json[r'diary_closed'] = null;
    }
      json[r'photos'] = this.photos;
      json[r'transcripts'] = this.transcripts;
    return json;
  }

  /// Returns a new [CustomerShift] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerShift? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CustomerShift[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CustomerShift[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CustomerShift(
        id: mapValueOfType<String>(json, r'id')!,
        plannedDate: mapDateTime(json, r'planned_date', r'')!,
        windowStart: mapValueOfType<String>(json, r'window_start')!,
        windowEnd: mapValueOfType<String>(json, r'window_end')!,
        memberName: mapValueOfType<String>(json, r'member_name')!,
        nodeTitle: mapValueOfType<String>(json, r'node_title'),
        status: ShiftStatus.fromJson(json[r'status'])!,
        checkInAt: mapDateTime(json, r'check_in_at', r''),
        checkInVerified: mapValueOfType<bool>(json, r'check_in_verified'),
        checkOutAt: mapDateTime(json, r'check_out_at', r''),
        percentDone: mapValueOfType<int>(json, r'percent_done'),
        note: mapValueOfType<String>(json, r'note'),
        tasksDone: json[r'tasks_done'] is Iterable
            ? (json[r'tasks_done'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        diaryClosed: mapValueOfType<bool>(json, r'diary_closed'),
        photos: CustomerPhoto.listFromJson(json[r'photos']),
        transcripts: json[r'transcripts'] is Iterable
            ? (json[r'transcripts'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<CustomerShift> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerShift>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerShift.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerShift> mapFromJson(dynamic json) {
    final map = <String, CustomerShift>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerShift.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerShift-objects as value to a dart map
  static Map<String, List<CustomerShift>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerShift>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerShift.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'planned_date',
    'window_start',
    'window_end',
    'member_name',
    'status',
    'photos',
    'transcripts',
  };
}

