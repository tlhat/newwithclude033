import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/letters/models/english_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/screens/english_letter_video_screen.dart';
import 'package:haneen_kids_vod/shared/widgets/kid_friendly_big_back_button.dart';

/// "حروف إنجليزي": a section of its own, kept apart from the Arabic letters.
///
/// Every tile plays one short bundled clip (capital + small letter with an
/// English word). Nothing here needs the internet, and nothing here is
/// locked: the section is free so a parent can judge it before paying.
class EnglishLettersSectionScreen extends StatelessWidget {
  const EnglishLettersSectionScreen({super.key});

  static const String screenTitle = '🅰️ حروف إنجليزي';

  @override
  Widget build(BuildContext context) {
    final List<EnglishLetterVideo> clips = EnglishLettersCatalog.clips;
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
              const Expanded(
                child: Text(
                  screenTitle,
                  // The app bar here is always dark navy, so the title sets
                  // its own white colour instead of following the theme (a
                  // light-mode theme would otherwise paint it dark on dark).
                  style: TextStyle(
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
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E7490), Color(0xFF155E75)],
                ),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: const Color(0xFF22D3EE).withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  const Text('🅰️', style: TextStyle(fontSize: 30)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'كل حرف له فيديو قصير',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'اضغط على الحرف يتفرج. القسم ده لوحده ومش مخلوط مع الحروف العربية.',
                          style:
                              TextStyle(fontSize: 12, color: Color(0xFFCFFAFE)),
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
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.86,
              ),
              itemCount: clips.length,
              itemBuilder: (BuildContext ctx, int i) {
                return _LetterTile(
                  clip: clips[i],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EnglishLetterVideoScreen(
                          clips: clips,
                          startIndex: i,
                          pathSection: PathVideoSections.englishLetters,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'الباقي قريبًا',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              key: const ValueKey<String>('upcoming_letters'),
              spacing: 8,
              runSpacing: 8,
              children: EnglishLettersCatalog.upcomingLetters
                  .map((String letter) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          '${letter.toUpperCase()} $letter',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white54,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  final EnglishLetterVideo clip;
  final VoidCallback onTap;

  const _LetterTile({required this.clip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('letter_tile_${clip.letter}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF312E81), Color(0xFF1E1B4B)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF14B8A6).withOpacity(0.6),
              width: 1.4,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      clip.title,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.play_circle_fill_rounded,
                      color: Color(0xFF14B8A6),
                      size: 26,
                    ),
                  ],
                ),
              ),
              if (!clip.hasSound)
                const Positioned(
                  top: 6,
                  left: 6,
                  child: Icon(
                    Icons.volume_off_rounded,
                    color: Color(0xFFFCA5A5),
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
