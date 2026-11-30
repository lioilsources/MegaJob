import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'outbox.dart';

/// Why there is no position; shown with an ARB text.
class LocationError implements Exception {
  const LocationError(this.code);

  /// `location_off`, `location_denied` or `location_timeout`.
  final String code;
}

/// One position, asked for only at the moment of a capture during a shift
/// (hard rule 2). Nothing runs in the background.
abstract class Locator {
  Future<Fix> fix();
}

class DeviceLocator implements Locator {
  @override
  Future<Fix> fix() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationError('location_off');
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      throw const LocationError('location_denied');
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)));
      return Fix(lat: pos.latitude, lon: pos.longitude, accuracyM: pos.accuracy.round(), mock: pos.isMocked);
    } on Exception {
      throw const LocationError('location_timeout');
    }
  }
}

final locatorProvider = Provider<Locator>((ref) => DeviceLocator());

/// The clock of captures; tests fix it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
