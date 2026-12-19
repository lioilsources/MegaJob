import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App version, kept equal to pubspec.yaml by a test.
const kAppVersion = '0.1.0';

/// Numeric App Store id for the "Rate the app" row. Not in StoreMetrics
/// apps.yaml yet; without it iOS opens nothing and Android uses the package.
const String? kAppStoreId = null;

/// The main success of the craftsman app: a saved departure ends the shift.
const kCoreAction = 'shift_checked_out';

/// Store rating through ol1n_liveops. The package decides whether the native
/// dialog shows; the app only reports successes and opens the store page.
abstract interface class Rating {
  void success(String action);
  Future<void> openStorePage();
}

class LiveOpsRating implements Rating {
  const LiveOpsRating();

  @override
  void success(String action) {
    Ol1nLiveOps.coreAction(action);
    Ol1nLiveOps.review.happyMoment(action);
  }

  @override
  Future<void> openStorePage() => Ol1nLiveOps.review.openStorePage();
}

final ratingProvider = Provider<Rating>((ref) => const LiveOpsRating());

Future<void> initRating() => Ol1nLiveOps.init(LiveOpsConfig(
      app: 'megajob',
      appVersion: kAppVersion,
      appStoreId: kAppStoreId,
      store: PrefsLiveOpsStore(),
    ));

class PrefsLiveOpsStore implements LiveOpsStore {
  @override
  Future<String?> read(String k) async => (await SharedPreferences.getInstance()).getString(k);
  @override
  Future<void> write(String k, String v) async => (await SharedPreferences.getInstance()).setString(k, v);
  @override
  Future<void> remove(String k) async => (await SharedPreferences.getInstance()).remove(k);
}
