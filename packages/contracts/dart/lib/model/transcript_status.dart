//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class TranscriptStatus {
  /// Instantiate a new enum with the provided [value].
  const TranscriptStatus._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const pending = TranscriptStatus._(r'pending');
  static const done = TranscriptStatus._(r'done');
  static const failed = TranscriptStatus._(r'failed');

  /// List of all possible values in this [enum][TranscriptStatus].
  static const values = <TranscriptStatus>[
    pending,
    done,
    failed,
  ];

  static TranscriptStatus? fromJson(dynamic value) => TranscriptStatusTypeTransformer().decode(value);

  static List<TranscriptStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TranscriptStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TranscriptStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TranscriptStatus] to String,
/// and [decode] dynamic data back to [TranscriptStatus].
class TranscriptStatusTypeTransformer {
  factory TranscriptStatusTypeTransformer() => _instance ??= const TranscriptStatusTypeTransformer._();

  const TranscriptStatusTypeTransformer._();

  String encode(TranscriptStatus data) => data.value;

  /// Decodes a [dynamic value][data] to a TranscriptStatus.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TranscriptStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'pending': return TranscriptStatus.pending;
        case r'done': return TranscriptStatus.done;
        case r'failed': return TranscriptStatus.failed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [TranscriptStatusTypeTransformer] instance.
  static TranscriptStatusTypeTransformer? _instance;
}

