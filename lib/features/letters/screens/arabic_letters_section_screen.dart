import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/letters/models/arabic_letter_media.dart';
import 'package:haneen_kids_vod/features/letters/screens/arabic_letter_video_screen.dart';
import 'package:haneen_kids_vod/shared/widgets/kid_friendly_big_back_button.dart';

/// "حروف عربي": the alphabet section, one clip per letter, all 28.
///
/// It is free (no subscription lock) and works offline: every clip ships
/// inside the app. The English letters stay in their own separate section.
class ArabicLettersSectionScreen extends StatelessWidget {
  const ArabicLettersSectionScreen({super.key});

  static const String screenTitle = '🔤 حروف عربي';

  @override
  Widget build(BuildContext context) {
    final List<ArabicLetterVideo> clips = ArabicLettersCatalog.clips;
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
                  // The bar is always dark navy here, so the title carries its
                  // own colour instead of following a light theme.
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
                  colors: [Color(0xFF7C2D12), Color(0xFF9A3412)],
                ),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: const Color(0xFFFB923C).withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  const Text('🔤', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الـ٢٨ حرف كلهم فيديو',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'اضغط على الحرف، اسمع اسمه وكلمته، والحرف الكبير فاضل على الشاشة طول الفيديو.',
                          style:
                              TextStyle(fontSize: 12, color: Color(0xFFFFEDD5)),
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
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.92,
              ),
              itemCount: clips.length,
              itemBuilder: (BuildContext ctx, int i) {
                return _ArabicLetterTile(
                  clip: clips[i],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ArabicLetterVideoScreen(
                          clips: clips,
                          startIndex: i,
                          pathSection: PathVideoSections.arabicLetters,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'كل الحروف موجودة. لو حرف مش شغال على جهازك، الفيديو بيقولك كده بالعربي.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArabicLetterTile extends StatelessWidget {
  final ArabicLetterVideo clip;
  final VoidCallback onTap;

  const _ArabicLetterTile({required this.clip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('arabic_letter_tile_${clip.key}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF1E1B4B)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFFBBF24).withOpacity(0.55),
              width: 1.4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                clip.letter,
                style: const TextStyle(
                  fontSize: 40,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                clip.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFDE68A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
