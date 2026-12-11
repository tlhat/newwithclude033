import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => Entitlements.subscribed.value = false);

  test('free tier: tier 1 lessons, first stories and games only', () {
    expect(Entitlements.academyLessonLocked(1), isFalse);
    expect(Entitlements.academyLessonLocked(2), isTrue);
    expect(Entitlements.storyLocked(Entitlements.freeStoryCount - 1), isFalse);
    expect(Entitlements.storyLocked(Entitlements.freeStoryCount), isTrue);
    expect(Entitlements.gameLocked(0), isFalse);
    expect(Entitlements.gameLocked(Entitlements.freeGameCount), isTrue);
  });

  test('an active subscription unlocks all the paid content', () {
    Entitlements.syncFrom(true);
    expect(Entitlements.academyLessonLocked(4), isFalse);
    expect(Entitlements.storyLocked(50), isFalse);
    expect(Entitlements.gameLocked(50), isFalse);
  });

  test('when the subscription ends the paid content locks again', () {
    Entitlements.syncFrom(true);
    expect(Entitlements.storyLocked(50), isFalse);
    Entitlements.syncFrom(false);
    expect(Entitlements.academyLessonLocked(4), isTrue);
    expect(Entitlements.storyLocked(50), isTrue);
    expect(Entitlements.gameLocked(50), isTrue);
  });

  test('startup wipes the old on-device test switch', () async {
    SharedPreferences.setMockInitialValues(
        <String, Object>{Entitlements.legacyTestSwitchKey: true});
    await Entitlements.load();
    final SharedPreferences p = await SharedPreferences.getInstance();
    expect(p.getBool(Entitlements.legacyTestSwitchKey), isNull);
  });
}
