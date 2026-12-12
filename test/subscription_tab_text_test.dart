import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/features/activities/models/academy_track_lesson_model.dart';
import 'package:haneen_kids_vod/features/subscriptions/screens/subscriptions_tab.dart';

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
}
