import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/letters/models/arabic_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/screens/arabic_letters_section_screen.dart';
import 'package:haneen_kids_vod/features/letters/screens/arabic_letter_video_screen.dart';

/// The Arabic-letters section has to be complete: all 28 letters, in order,
/// one clip each, all really inside the build. These tests fail loudly when a
/// clip is missing, a letter is unmapped, or a tile opens the wrong letter.
void main() {
  void useTallScreen(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 4600);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  test('all 28 letters are there, in alphabet order, once each', () {
    final List<String> letters = ArabicLettersCatalog.clips
        .map((ArabicLetterVideo c) => c.letter)
        .toList();
    expect(letters, ArabicLettersCatalog.alphabet);
    expect(letters.length, 28);
    expect(letters.toSet().length, 28);
    final List<String> keys = ArabicLettersCatalog.clips
        .map((ArabicLetterVideo c) => c.key)
        .toList();
    expect(keys.toSet().length, keys.length);
  });

  test('every letter has a name and a matching file name', () {
    for (final ArabicLetterVideo clip in ArabicLettersCatalog.clips) {
      expect(clip.name.trim().isNotEmpty, isTrue, reason: clip.key);
      expect(clip.assetPath,
          endsWith('/letter_${clip.key}_01.mp4'),
          reason: clip.key);
      expect(clip.assetPath,
          startsWith('${ArabicLettersCatalog.assetFolder}/'));
    }
  });

  test('every clip is a real file in the repo and is not empty', () {
    for (final ArabicLetterVideo clip in ArabicLettersCatalog.clips) {
      final File f = File(clip.assetPath);
      expect(f.existsSync(), isTrue, reason: 'missing ${clip.assetPath}');
      expect(f.lengthSync(), greaterThan(100000),
          reason: 'suspiciously small: ${clip.assetPath}');
    }
  });

  test('pubspec bundles the clip folder', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/video/arabic_letters/'), isTrue);
  });

  testWidgets('the section shows one tile per letter', (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: ArabicLettersSectionScreen()));
    for (final ArabicLetterVideo clip in ArabicLettersCatalog.clips) {
      expect(
          find.byKey(ValueKey<String>('arabic_letter_tile_${clip.key}')),
          findsOneWidget,
          reason: 'no tile for ${clip.key}');
    }
  });

  testWidgets('a tile opens its letter and the badge holds the letter',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: ArabicLettersSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('arabic_letter_tile_baa')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(ArabicLetterVideoScreen), findsOneWidget);
    final Finder badge =
        find.byKey(const ValueKey<String>('letter_badge'));
    expect(badge, findsOneWidget);
    // The grid stays behind the player route, so look inside the player only.
    expect(find.descendant(of: badge, matching: find.text('ب')), findsOneWidget);
    expect(find.descendant(of: badge, matching: find.text('باء')),
        findsOneWidget);
  });

  testWidgets('next moves to the following letter', (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: ArabicLettersSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('arabic_letter_tile_alif')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final Finder badge =
        find.byKey(const ValueKey<String>('letter_badge'));
    expect(find.descendant(of: badge, matching: find.text('ألف')),
        findsOneWidget);
    await t.tap(find.byIcon(Icons.skip_next_rounded));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.descendant(of: badge, matching: find.text('باء')),
        findsOneWidget);
  });
}
