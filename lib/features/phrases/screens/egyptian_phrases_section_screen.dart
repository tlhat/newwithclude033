import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/phrases/models/egyptian_phrase_media.dart';
import 'package:haneen_kids_vod/features/phrases/screens/egyptian_phrase_video_screen.dart';
import 'package:haneen_kids_vod/shared/widgets/kid_friendly_big_back_button.dart';

/// "جمل مصرية": 15 everyday sentences a child actually uses at home.
///
/// The phrase is not written on the clip, so the tile carries the Arabic text.
/// Free like the two letters sections, and it works offline.
class EgyptianPhrasesSectionScreen extends StatelessWidget {
  const EgyptianPhrasesSectionScreen({super.key});

  static const String screenTitle = '🗣️ جمل مصرية';

  @override
  Widget build(BuildContext context) {
    final List<EgyptianPhraseVideo> clips = EgyptianPhrasesCatalog.clips;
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
                  colors: [Color(0xFF065F46), Color(0xFF064E3B)],
                ),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: const Color(0xFF34D399).withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  const Text('🗣️', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '١٥ جملة بيقولها كل يوم',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'الجملة بتتقال مرتين وبعدها «يلا قول معايا». خلي الطفل يردد وراها.',
                          style:
                              TextStyle(fontSize: 12, color: Color(0xFFD1FAE5)),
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
                childAspectRatio: 1.55,
              ),
              itemCount: clips.length,
              itemBuilder: (BuildContext ctx, int i) {
                return _PhraseTile(
                  clip: clips[i],
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EgyptianPhraseVideoScreen(
                          clips: clips,
                          startIndex: i,
                          pathSection: PathVideoSections.phrases,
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

class _PhraseTile extends StatelessWidget {
  final EgyptianPhraseVideo clip;
  final VoidCallback onTap;

  const _PhraseTile({required this.clip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('phrase_tile_${clip.key}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF134E4A), Color(0xFF1E1B4B)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF34D399).withOpacity(0.55),
              width: 1.4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                clip.text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Icon(
                Icons.play_circle_fill_rounded,
                color: Color(0xFF34D399),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
