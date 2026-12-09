import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/phrases/models/egyptian_phrase_media.dart';
import 'package:haneen_kids_vod/features/phrases/screens/egyptian_phrases_section_screen.dart';
import 'package:haneen_kids_vod/features/phrases/screens/egyptian_phrase_video_screen.dart';

/// The phrases section only works if every clip is in the build and every
/// clip has its sentence. These tests fail when one is missing or unmapped.
void main() {
  void useTallScreen(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 3000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  test('all 15 phrases are there, once each, with Arabic text', () {
    expect(EgyptianPhrasesCatalog.clips.length, 15);
    final List<String> keys =
        EgyptianPhrasesCatalog.clips.map((EgyptianPhraseVideo c) => c.key).toList();
    expect(keys.toSet().length, 15);
    for (final EgyptianPhraseVideo clip in EgyptianPhrasesCatalog.clips) {
      expect(clip.text.trim().isNotEmpty, isTrue, reason: clip.key);
      expect(clip.assetPath, contains(clip.key), reason: clip.key);
    }
  });

  test('every clip is a real file in the repo and is not empty', () {
    for (final EgyptianPhraseVideo clip in EgyptianPhrasesCatalog.clips) {
      final File f = File(clip.assetPath);
      expect(f.existsSync(), isTrue, reason: 'missing ${clip.assetPath}');
      expect(f.lengthSync(), greaterThan(100000),
          reason: 'suspiciously small: ${clip.assetPath}');
    }
  });

  test('pubspec bundles the clip folder', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/video/phrases/'), isTrue);
  });

  testWidgets('the section shows one tile per phrase', (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: EgyptianPhrasesSectionScreen()));
    for (final EgyptianPhraseVideo clip in EgyptianPhrasesCatalog.clips) {
      expect(find.byKey(ValueKey<String>('phrase_tile_${clip.key}')),
          findsOneWidget,
          reason: 'no tile for ${clip.key}');
    }
  });

  testWidgets('a tile opens its phrase and the badge holds the sentence',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: EgyptianPhrasesSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('phrase_tile_ana_gaaan')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(EgyptianPhraseVideoScreen), findsOneWidget);
    final Finder badge = find.byKey(const ValueKey<String>('phrase_badge'));
    expect(badge, findsOneWidget);
    expect(find.descendant(of: badge, matching: find.text('أنا جعان')),
        findsOneWidget);
  });

  testWidgets('next moves to the following phrase', (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: EgyptianPhrasesSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('phrase_tile_ayez_maya')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final Finder badge = find.byKey(const ValueKey<String>('phrase_badge'));
    expect(find.descendant(of: badge, matching: find.text('عايز ميّة')),
        findsOneWidget);
    await t.tap(find.byIcon(Icons.skip_next_rounded));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.descendant(of: badge, matching: find.text('أنا جعان')),
        findsOneWidget);
  });
}
