import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/vocab/models/vocab_clip.dart';
import 'package:haneen_kids_vod/features/vocab/screens/vocab_video_screen.dart';
import 'package:haneen_kids_vod/shared/widgets/kid_friendly_big_back_button.dart';

/// One grid section for a vocabulary catalog.
///
/// The text is on the tile because it is not on the clip: المدود shows the
/// long-vowel pair with the word underneath, الكلمات shows the word alone.
class VocabSectionScreen extends StatelessWidget {
  final String screenTitle;
  final String headerTitle;
  final String headerBody;
  final String headerEmoji;
  final List<VocabClip> clips;
  final Color accent;
  final Color headerStart;
  final Color headerEnd;
  final Color tileStart;
  final Color tileEnd;
  final String tileKeyPrefix;

  /// Which "مساري" section this grid is, so a finished clip marks the step.
  final String? pathSection;

  const VocabSectionScreen({
    super.key,
    required this.screenTitle,
    required this.headerTitle,
    required this.headerBody,
    required this.headerEmoji,
    required this.clips,
    required this.accent,
    required this.headerStart,
    required this.headerEnd,
    required this.tileStart,
    required this.tileEnd,
    required this.tileKeyPrefix,
    this.pathSection,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E1B4B),
          automaticallyImplyLeading: false,
          toolbarHeight: 70,
          titleSpacing: 12,
          title: Row(
            children: [
              KidFriendlyBigBackButton(
                label: 'رجوع',
                accentColor: const Color(0xFFF59E0B),
                onPressed: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  screenTitle,
                  // The bar is always dark navy here, so the title carries its
                  // own colour instead of following a light theme.
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [headerStart, headerEnd]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent.withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  Text(headerEmoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headerTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          headerBody,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFFE0F2FE)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.45,
              ),
              itemCount: clips.length,
              itemBuilder: (BuildContext ctx, int i) {
                return _VocabTile(
                  clip: clips[i],
                  accent: accent,
                  tileStart: tileStart,
                  tileEnd: tileEnd,
                  tileKeyPrefix: tileKeyPrefix,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VocabVideoScreen(
                          clips: clips,
                          startIndex: i,
                          accent: accent,
                          pathSection: pathSection,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabTile extends StatelessWidget {
  final VocabClip clip;
  final Color accent;
  final Color tileStart;
  final Color tileEnd;
  final String tileKeyPrefix;
  final VoidCallback onTap;

  const _VocabTile({
    required this.clip,
    required this.accent,
    required this.tileStart,
    required this.tileEnd,
    required this.tileKeyPrefix,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('${tileKeyPrefix}_${clip.key}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [tileStart, tileEnd],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withOpacity(0.55), width: 1.4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (clip.pair.isNotEmpty)
                Text(
                  clip.pair,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              if (clip.pair.isNotEmpty) const SizedBox(height: 2),
              Text(
                clip.word,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: clip.pair.isEmpty ? 18 : 15,
                  height: 1.25,
                  fontWeight:
                      clip.pair.isEmpty ? FontWeight.bold : FontWeight.w600,
                  color: clip.pair.isEmpty
                      ? Colors.white
                      : const Color(0xFFE2E8F0),
                ),
              ),
              const SizedBox(height: 6),
              Icon(Icons.play_circle_fill_rounded, color: accent, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

/// "المدود": a letter with a long vowel, then a word. 30 clips.
class MaddSectionScreen extends StatelessWidget {
  const MaddSectionScreen({super.key});

  static const String screenTitle = '📖 المدود';

  @override
  Widget build(BuildContext context) {
    return const VocabSectionScreen(
      screenTitle: screenTitle,
      headerEmoji: '📖',
      headerTitle: '٣٠ مدة: الحرف مع المد والكلمة',
      headerBody: 'با… باب، بو… بوم. الصوت مش بيقول المد في كل المقاطع، '
          'فالمد مكتوب فوق الكلمة.',
      clips: MaddCatalog.clips,
      pathSection: PathVideoSections.madd,
      accent: Color(0xFF38BDF8),
      headerStart: Color(0xFF075985),
      headerEnd: Color(0xFF0C4A6E),
      tileStart: Color(0xFF0C4A6E),
      tileEnd: Color(0xFF1E1B4B),
      tileKeyPrefix: 'madd_tile',
    );
  }
}

/// "كلمات": ten standalone words. 10 clips.
class ArabicWordsSectionScreen extends StatelessWidget {
  const ArabicWordsSectionScreen({super.key});

  static const String screenTitle = '🧸 كلمات';

  @override
  Widget build(BuildContext context) {
    return const VocabSectionScreen(
      screenTitle: screenTitle,
      headerEmoji: '🧸',
      headerTitle: '١٠ كلمات من حول الطفل',
      headerBody: 'قطة، كلب، أرنب، فيل… الكلمة مكتوبة على الكارت لأن الفيديو '
          'مش بينطقها كلها.',
      clips: ArabicWordsCatalog.clips,
      pathSection: PathVideoSections.words,
      accent: Color(0xFFFBBF24),
      headerStart: Color(0xFF92400E),
      headerEnd: Color(0xFF78350F),
      tileStart: Color(0xFF78350F),
      tileEnd: Color(0xFF1E1B4B),
      tileKeyPrefix: 'word_tile',
    );
  }
}
