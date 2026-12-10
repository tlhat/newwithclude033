import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/vocab/models/vocab_clip.dart';
import 'package:haneen_kids_vod/features/vocab/screens/vocab_section_screen.dart';
import 'package:haneen_kids_vod/features/vocab/screens/vocab_video_screen.dart';

/// The two vocabulary sections have to be complete: 30 المدود clips and 10
/// words, each with its text, each file really in the build, and a tile that
/// opens the right clip with the text pinned on screen.
void main() {
  void useTallScreen(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 5600);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  test('المدود has 30 clips, each with a pair and a word', () {
    final List<VocabClip> clips = MaddCatalog.clips;
    expect(clips.length, 30);
    expect(clips.map((VocabClip c) => c.key).toSet().length, 30);
    for (final VocabClip c in clips) {
      expect(c.pair.trim().isNotEmpty, isTrue, reason: c.key);
      expect(c.word.trim().isNotEmpty, isTrue, reason: c.key);
      expect(c.assetPath, startsWith('${MaddCatalog.assetFolder}/'));
      expect(c.assetPath, endsWith('.mp4'));
      expect(File(c.assetPath).existsSync(), isTrue,
          reason: 'missing ${c.assetPath}');
      expect(File(c.assetPath).lengthSync(), greaterThan(100000),
          reason: 'suspiciously small: ${c.assetPath}');
    }
  });

  test('المدود covers the three long vowels in order', () {
    // a, oo, ee for each letter the batch covers: the first three clips are
    // با، بو، بي, so the order in the file names must match.
    expect(MaddCatalog.clips[0].pair, 'با');
    expect(MaddCatalog.clips[1].pair, 'بو');
    expect(MaddCatalog.clips[2].pair, 'بي');
    expect(MaddCatalog.clips[29].word, 'ليمون');
  });

  test('الكلمات has 10 words with no pair', () {
    final List<VocabClip> clips = ArabicWordsCatalog.clips;
    expect(clips.length, 10);
    expect(clips.map((VocabClip c) => c.key).toSet().length, 10);
    for (final VocabClip c in clips) {
      expect(c.pair, isEmpty, reason: c.key);
      expect(c.word.trim().isNotEmpty, isTrue, reason: c.key);
      expect(c.assetPath, startsWith('${ArabicWordsCatalog.assetFolder}/'));
      expect(File(c.assetPath).existsSync(), isTrue,
          reason: 'missing ${c.assetPath}');
      expect(File(c.assetPath).lengthSync(), greaterThan(100000),
          reason: 'suspiciously small: ${c.assetPath}');
    }
    expect(clips.first.word, 'قطة');
    expect(clips.last.word, 'موزة');
  });

  test('pubspec bundles both new clip folders', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/video/madd/'), isTrue);
    expect(pubspec.contains('- assets/video/words/'), isTrue);
  });

  testWidgets('المدود shows one tile per clip, with the pair and the word',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: MaddSectionScreen()));
    for (final VocabClip c in MaddCatalog.clips) {
      final Finder tile = find.byKey(ValueKey<String>('madd_tile_${c.key}'));
      expect(tile, findsOneWidget, reason: 'no tile for ${c.key}');
      expect(find.descendant(of: tile, matching: find.text(c.word)),
          findsOneWidget,
          reason: 'tile ${c.key} does not show ${c.word}');
    }
    // The pair is written on the tile because the audio often drops it.
    expect(find.text('با'), findsOneWidget);
  });

  testWidgets('a المدود tile opens its clip and the badge holds pair + word',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: MaddSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('madd_tile_madd_01_baa_baab')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(VocabVideoScreen), findsOneWidget);
    final Finder badge = find.byKey(const ValueKey<String>('vocab_badge'));
    expect(badge, findsOneWidget);
    expect(find.descendant(of: badge, matching: find.text('با')), findsOneWidget);
    expect(find.descendant(of: badge, matching: find.text('باب')),
        findsOneWidget);
  });

  testWidgets('الكلمات shows 10 tiles and opens the first word',
      (WidgetTester t) async {
    useTallScreen(t);
    await t.pumpWidget(const MaterialApp(home: ArabicWordsSectionScreen()));
    for (final VocabClip c in ArabicWordsCatalog.clips) {
      expect(find.byKey(ValueKey<String>('word_tile_${c.key}')),
          findsOneWidget,
          reason: 'no tile for ${c.key}');
    }
    await t.tap(find.byKey(const ValueKey<String>('word_tile_item_31_qotta')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    final Finder badge = find.byKey(const ValueKey<String>('vocab_badge'));
    expect(badge, findsOneWidget);
    expect(find.descendant(of: badge, matching: find.text('قطة')),
        findsOneWidget);
  });

  testWidgets('tiles fit a small phone without overflow',
      (WidgetTester t) async {
    // A real phone is about 360 logical pixels wide, far narrower than the
    // tall test screen, so the pair and the word have to fit here too.
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const MaterialApp(home: MaddSectionScreen()));
    await t.pump();
    expect(t.takeException(), isNull);
    await t.pumpWidget(const MaterialApp(home: ArabicWordsSectionScreen()));
    await t.pump();
    expect(t.takeException(), isNull);
    // And the player badge has to fit as well.
    await t.pumpWidget(const MaterialApp(home: MaddSectionScreen()));
    await t.tap(find.byKey(const ValueKey<String>('madd_tile_madd_01_baa_baab')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
  });
}
