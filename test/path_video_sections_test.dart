import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/features/home/path_progress.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/home/screens/my_path_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Entitlements.subscribed.value = false;
  });

  test('the custom path carries all five video sections', () {
    final Set<String> sections = <String>{};
    for (final int age in <int>[3, 4, 5, 6, 7, 9]) {
      for (final PathStep s in MyPathPlan.stepsFor(age)) {
        if (s.section == null) continue;
        expect(PathVideoSections.isKnown(s.section!), isTrue,
            reason: '${s.title} age $age');
        expect(s.tab, -1, reason: '${s.title} age $age');
        expect(PathVideoSections.screenFor(s.section!), isNotNull,
            reason: '${s.title} age $age');
        sections.add(s.section!);
      }
    }
    expect(sections, containsAll(PathVideoSections.all));
  });

  test('no two video steps in one plan share the same section', () {
    for (final int age in <int>[3, 4, 5, 6, 7, 9]) {
      final List<String> kinds = MyPathPlan.stepsFor(age)
          .where((PathStep s) => s.isVideo)
          .map((PathStep s) => s.progressKind)
          .toList();
      expect(kinds.every((String k) => k.isNotEmpty), isTrue,
          reason: 'age $age');
      expect(kinds.toSet().length, kinds.length, reason: 'age $age');
    }
  });

  test('a video step is done only after a clip really ends', () async {
    final List<String> kinds = <String>[
      PathProgress.videoKind(PathVideoSections.words),
    ];
    Map<String, int> counts =
        await PathProgress.countsToday('c1', kinds: kinds);
    expect(PathProgress.doneFlagsForKinds(kinds, counts), <bool>[false]);

    await PathProgress.record('c1', kinds.first);
    counts = await PathProgress.countsToday('c1', kinds: kinds);
    expect(PathProgress.doneFlagsForKinds(kinds, counts), <bool>[true]);
  });

  test('a clip in one section never marks another section', () async {
    final List<String> kinds = <String>[
      PathProgress.videoKind(PathVideoSections.madd),
      PathProgress.videoKind(PathVideoSections.words),
    ];
    await PathProgress.record('c1', kinds.first);
    final Map<String, int> counts =
        await PathProgress.countsToday('c1', kinds: kinds);
    expect(PathProgress.doneFlagsForKinds(kinds, counts), <bool>[true, false]);
  });

  test('the custom path is open only with an active subscription', () {
    Entitlements.subscribed.value = false;
    expect(MyPathPlan.locked, isTrue);
    Entitlements.subscribed.value = true;
    expect(MyPathPlan.locked, isFalse);
    Entitlements.subscribed.value = false;
    expect(MyPathPlan.locked, isTrue);
  });
}
