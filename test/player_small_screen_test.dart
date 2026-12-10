import 'package:flutter/material.dart' hide Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/letters/models/arabic_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/models/english_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/screens/arabic_letter_video_screen.dart';
import 'package:haneen_kids_vod/features/letters/screens/english_letter_video_screen.dart';
import 'package:haneen_kids_vod/features/phrases/models/egyptian_phrase_media.dart';
import 'package:haneen_kids_vod/features/phrases/screens/egyptian_phrase_video_screen.dart';
import 'package:haneen_kids_vod/features/vocab/models/vocab_clip.dart';
import 'package:haneen_kids_vod/features/vocab/screens/vocab_video_screen.dart';

/// Every video player has to fit a small phone. A parent with a 320 or 360 dp
/// wide phone is normal, and an overflowing control row shows as a striped bar
/// over the clip, so this guards all four players.
void main() {
  for (final Size size in <Size>[
    const Size(320, 700),
    const Size(360, 800),
  ]) {
    testWidgets('players fit a ${size.width.toInt()}dp wide screen',
        (WidgetTester t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final List<Widget> players = <Widget>[
        ArabicLetterVideoScreen(
            clips: ArabicLettersCatalog.clips, startIndex: 0),
        EnglishLetterVideoScreen(
            clips: EnglishLettersCatalog.clips, startIndex: 0),
        EgyptianPhraseVideoScreen(
            clips: EgyptianPhrasesCatalog.clips, startIndex: 0),
        VocabVideoScreen(clips: MaddCatalog.clips, startIndex: 0),
        VocabVideoScreen(clips: ArabicWordsCatalog.clips, startIndex: 0),
      ];
      for (final Widget player in players) {
        await t.pumpWidget(MaterialApp(home: player));
        await t.pump();
        await t.pump(const Duration(milliseconds: 300));
        expect(t.takeException(), isNull,
            reason: '${player.runtimeType} overflows at ${size.width}dp');
      }
    });
  }
}
