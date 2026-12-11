import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What is free and what needs a subscription.
///
/// [subscribed] follows the real Google Play Billing state (see
/// `BillingService`): any of the four subscriptions opens the paid content, and
/// the locks come back when the subscription ends or the local grace window
/// runs out. `AppInitializer` connects the two; nothing here talks to the
/// store by itself.
class Entitlements {
  /// Academy: tier 1 (تمهيدي) lessons are free, higher tiers are paid.
  static const int freeAcademyMaxTier = 1;

  /// Interactive stories: the first N are free.
  static const int freeStoryCount = 3;

  /// Brain games: the first N entries of the hub are free.
  static const int freeGameCount = 5;

  /// The old on-device test switch ("فتح المحتوى المدفوع (تجريبي)").
  /// The switch is gone from the app; this key is only wiped so a phone that
  /// had it switched on does not stay unlocked.
  static const String legacyTestSwitchKey = 'entitlement_stub_subscribed';

  static final ValueNotifier<bool> subscribed = ValueNotifier<bool>(false);

  /// Startup: remove the old test switch. The billing state is applied by
  /// [syncFrom] once Google Play answers.
  static Future<void> load() async {
    try {
      final SharedPreferences p = await SharedPreferences.getInstance();
      if (p.containsKey(legacyTestSwitchKey)) {
        await p.remove(legacyTestSwitchKey);
      }
    } catch (_) {}
  }

  /// Called whenever the billing state changes: purchase, restore, expiry.
  static void syncFrom(bool isSubscribed) {
    if (subscribed.value != isSubscribed) subscribed.value = isSubscribed;
  }

  static bool academyLessonLocked(int tierLevel) =>
      !subscribed.value && tierLevel > freeAcademyMaxTier;

  static bool storyLocked(int index) =>
      !subscribed.value && index >= freeStoryCount;

  static bool gameLocked(int index) =>
      !subscribed.value && index >= freeGameCount;
}
