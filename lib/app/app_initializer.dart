import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/core/safe_mode.dart';
import 'package:flutter/material.dart';
import 'package:haneen_kids_vod/core/regional/regional_settings.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'package:haneen_kids_vod/features/kidlock/kid_lock.dart';
import 'package:haneen_kids_vod/features/billing/billing_service.dart';
import 'package:haneen_kids_vod/features/home/path_progress.dart';

class AppInitializer {
  static Future<AppStateManager> initializeAppState() async {
    WidgetsFlutterBinding.ensureInitialized();
    // Low-end phones: keep decoded pictures small (default cap is 100 MB).
    PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;
    PaintingBinding.instance.imageCache.maximumSize = 120;
    await SafeMode.init();
    if (SafeMode.level >= 3) {
      PaintingBinding.instance.imageCache.maximumSizeBytes = 16 << 20;
      PaintingBinding.instance.imageCache.maximumSize = 40;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => SafeMode.risk(calm: const Duration(seconds: 20)));
    try {
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } catch (_) {}
    await LocalCredentialSecurityService.ensureKeystorePinPepperInitialized();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final AppStateManager appState = AppStateManager(prefs);
    await appState.initialize();
    try {
      await KidLock.restore();
    } catch (_) {}
    try {
      await RegionalSettings.instance.load();
      await Entitlements.load();
    } catch (_) {}
    PathProgress.activeChildIdProvider =
        () => appState.currentAccount?.activeChild.id;
    // The content locks follow the real Google Play Billing state: a purchase
    // or a restore opens the paid content, an expired subscription closes it.
    BillingService.instance.addListener(syncEntitlementsFromBilling);
    syncEntitlementsFromBilling();
    // Do not block start-up on the store.
    BillingService.instance.init();
    return appState;
  }

  /// Mirrors the billing state into [Entitlements] for the locks.
  static void syncEntitlementsFromBilling() =>
      Entitlements.syncFrom(BillingService.instance.isSubscribed);

  static Future<void> initializeAndRun() async {
    final AppStateManager appState = await initializeAppState();
    runApp(HaneenKidsApp(appState: appState));
  }
}
