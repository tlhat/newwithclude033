import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/features/activities/models/academy_track_lesson_model.dart';
import 'package:haneen_kids_vod/features/activities/models/interactive_educational_story_model.dart';
import 'package:haneen_kids_vod/features/brain_games/games_catalog.dart';
import 'package:haneen_kids_vod/features/subscriptions/screens/subscriptions_tab.dart';

String toArabicDigits(int n) {
  const String western = '0123456789';
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((String c) {
    final int i = western.indexOf(c);
    return i < 0 ? c : arabic[i];
  }).join();
}

void main() {
  test('the paid-lessons line shows a count, never a model instance', () {
    final String line = paidAcademyLessonsLine();
    expect(line.contains('Instance of'), isFalse);
    expect(line.contains('AcademyTrackLessonModel'), isFalse);
    expect(line.contains('دروس الأكاديمية:'), isTrue);
  });

  test('the paid-lessons count is the lessons above the free tier', () {
    final int expected = kHaneenAcademyCurriculum
        .where((AcademyTrackLessonModel l) =>
            l.tierLevel > Entitlements.freeAcademyMaxTier)
        .length;
    expect(paidAcademyLessonCount(), expected);
    expect(paidAcademyLessonCount(), greaterThan(0));
    expect(paidAcademyLessonCount(),
        lessThan(kHaneenAcademyCurriculum.length),
        reason: 'the free tier must keep at least one lesson');
  });

  test('the line carries the count in Arabic-Indic digits', () {
    const String arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    final String line = paidAcademyLessonsLine();
    final String countText = line
        .split('دروس الأكاديمية: ')
        .last
        .split(' درس')
        .first;
    expect(countText.isNotEmpty, isTrue);
    for (final String c in countText.split('')) {
      expect(arabicDigits.contains(c), isTrue,
          reason: 'expected Arabic-Indic digits, found "$c" in "$line"');
    }
  });

  test('the paid story count comes from the catalog, not a literal', () {
    expect(
        paidStoryCount(),
        AcademicStoriesRepository.defaultCatalog.length -
            Entitlements.freeStoryCount);
    expect(paidStoryCount(), greaterThan(0));
  });

  test('the paid game count comes from the games hub list, not a literal', () {
    expect(paidGameCount(),
        buildGamesMeta().length - Entitlements.freeGameCount);
    expect(paidGameCount(), greaterThan(0));
  });

  test('the three feature lines carry the computed counts', () {
    final List<String> lines = paidFeatureLines();
    expect(lines.length, 3);
    expect(lines[0], startsWith('📚 دروس الأكاديمية: '));
    expect(lines[1], startsWith('📖 القصص التفاعلية: '));
    expect(lines[2], startsWith('🧠 ألعاب الذكاء: '));
    expect(lines[1], contains(toArabicDigits(paidStoryCount())));
    expect(lines[2], contains(toArabicDigits(paidGameCount())));
    for (final String line in lines) {
      expect(line.contains('Instance of'), isFalse);
      expect(line.contains('Model'), isFalse);
    }
  });
}
