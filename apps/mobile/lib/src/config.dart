import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// API base URL, set with `--dart-define=API_URL=https://…`. Debug builds
/// fall back to the host machine; a release build without it refuses to start.
String defaultApiUrl({bool release = kReleaseMode, String fromEnv = const String.fromEnvironment('API_URL')}) {
  if (fromEnv.isNotEmpty) {
    if (release && !fromEnv.startsWith('https://')) {
      throw StateError('API_URL must be https in release builds (got $fromEnv)');
    }
    return fromEnv;
  }
  if (release) throw StateError('Release builds need --dart-define=API_URL=https://…');
  if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8080';
  return 'http://localhost:8080';
}

final apiBaseUrlProvider = Provider<String>((ref) => defaultApiUrl());
