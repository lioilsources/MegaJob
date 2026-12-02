import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Why there is no recording; shown with an ARB text.
class RecorderError implements Exception {
  const RecorderError(this.code);

  /// `microphone_denied`.
  final String code;
}

/// A finished voice note: AAC in an MP4 container.
class Recording {
  const Recording(this.bytes, this.durationMs);

  final Uint8List bytes;
  final int durationMs;
}

/// The microphone, only while the craftsman holds the record button
/// (hard rule 3: media only from the app's camera and microphone).
abstract class Recorder {
  Future<void> start();

  /// The note, or null when nothing was recorded.
  Future<Recording?> stop();
}

class DeviceRecorder implements Recorder {
  final _rec = AudioRecorder();
  final _clock = Stopwatch();
  String? _path;

  @override
  Future<void> start() async {
    if (!await _rec.hasPermission()) throw const RecorderError('microphone_denied');
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/voice-${DateTime.now().microsecondsSinceEpoch}.m4a';
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, numChannels: 1), path: _path!);
    _clock
      ..reset()
      ..start();
  }

  @override
  Future<Recording?> stop() async {
    final path = await _rec.stop() ?? _path;
    _clock.stop();
    if (path == null) return null;
    final f = File(path);
    if (!await f.exists()) return null;
    final bytes = await f.readAsBytes();
    await f.delete();
    return bytes.isEmpty ? null : Recording(bytes, _clock.elapsedMilliseconds);
  }
}

final recorderProvider = Provider<Recorder>((ref) => DeviceRecorder());
