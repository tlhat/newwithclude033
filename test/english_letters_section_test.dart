import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/letters/models/english_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/screens/english_letters_section_screen.dart';
import 'package:haneen_kids_vod/features/letters/screens/english_letter_video_screen.dart';

/// The English-letters section is only useful if the clips are really inside
/// the build. These tests fail loudly when a clip is missing, empty, or not
/// declared in pubspec, and they keep the "قريبًا" letters honest.
void main() {
  void useTallScreen(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 4200);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  test('the catalog covers a to s in order, once each', () {
    final List<String> letters = EnglishLettersCatalog.clips
        .map((EnglishLetterVideo c) => c.letter)
        .toList();
    expect(letters, 'abcdefghijklmnopqrs'.split(''));
    expect(letters.toSet().length, letters.length);
    expect(EnglishLettersCatalog.upcomingLetters,
        <String>['t', 'u', 'v', 'w', 'x', 'y', 'z']);
  });

  test('only letter g is marked without sound', () {
    final List<String> silent = EnglishLettersCatalog.clips
        .where((EnglishLetterVideo c) => !c.hasSound)
        .map((EnglishLetterVideo c) => c.letter)
        .toList();
    expect(silent, <String>['g']);
  });

  test('every clip is a real file in the repo and is not empty', () {
    for (final EnglishLetterVideo clip in EnglishLettersCatalog.clips) {
      expect(clip.assetPath,
          startsWith('${EnglishLettersCatalog.assetFolder}/'));
      final File f = File(clip.assetPath);
      expect(f.existsSync(), isTrue, reason: 'missing ${clip.assetPath}');
      expect(f.lengthSync(), greaterThan(100000),
          reason: 'suspiciously small: ${clip.assetPath}');
    }
  });

  test('pubspec bundles the clip folder', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/video/english_letters/'), isTrue);
  });

  testWidgets('the section shows a tile per clip and the upcoming letters',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: EnglishLettersSectionScreen()));
    for (final EnglishLetterVideo clip in EnglishLettersCatalog.clips) {
      expect(find.byKey(ValueKey<String>('letter_tile_${clip.letter}')),
          findsOneWidget,
          reason: 'no tile for ${clip.letter}');
    }
    expect(
        find.byKey(const ValueKey<String>('upcoming_letters')), findsOneWidget);
  });

  testWidgets('tapping a letter opens the player for that letter',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: EnglishLettersSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('letter_tile_b')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(EnglishLetterVideoScreen), findsOneWidget);
    expect(find.text('حرف B b'), findsOneWidget);
  });
}
