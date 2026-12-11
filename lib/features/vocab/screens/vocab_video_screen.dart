import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/core/safe_mode.dart';
import 'package:haneen_kids_vod/core/services/calm_voice_service.dart';
import 'package:haneen_kids_vod/features/vocab/models/vocab_clip.dart';
import 'package:haneen_kids_vod/features/home/path_progress.dart';
import 'package:haneen_kids_vod/shared/widgets/kid_friendly_big_back_button.dart';
import 'package:video_player/video_player.dart';

/// Plays one vocabulary clip with its text held on screen.
///
/// Used by المدود and الكلمات. The word is not written on the clip, and on most
/// المدود clips the long vowel is not said aloud either, so the pair and the
/// word stay pinned for the whole clip. Same controls as the letters and the
/// phrases: autoplay, tap to pause, replay, previous and next, and any other
/// narration is stopped before the clip's own sound starts.
class VocabVideoScreen extends StatefulWidget {
  final List<VocabClip> clips;
  final int startIndex;

  /// Set when the screen was opened from "مساري": a clip played to its
  /// end marks that path step done.
  final String? pathSection;
  final Color accent;

  const VocabVideoScreen({
    super.key,
    required this.clips,
    this.startIndex = 0,
    this.pathSection,
    this.accent = const Color(0xFF38BDF8),
  });

  @override
  State<VocabVideoScreen> createState() => _VocabVideoScreenState();
}

class _VocabVideoScreenState extends State<VocabVideoScreen> {
  late int _index;
  VideoPlayerController? _ctrl;
  bool _failed = false;
  bool _unavailable = false;
  bool _ended = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    SafeMode.risk();
    CalmVoiceService.instance.stopAllAudioImmediatelyForParentalGate();
    _index = widget.startIndex;
    if (_index < 0 || _index >= widget.clips.length) _index = 0;
    _load();
  }

  Future<void> _load() async {
    _disposeController();
    if (CalmVoiceService.isRunningInUnitTest) {
      // No video codec in unit tests: show the Arabic fallback instead.
      if (mounted) setState(() => _unavailable = true);
      return;
    }
    final VideoPlayerController c =
        VideoPlayerController.asset(widget.clips[_index].assetPath);
    _ctrl = c;
    c.addListener(_watch);
    try {
      await c.initialize();
      if (!mounted || _ctrl != c) {
        await c.dispose();
        return;
      }
      if (c.value.hasError) {
        setState(() => _failed = true);
        return;
      }
      setState(() {
        _ended = false;
        _playing = true;
      });
      await c.play();
    } catch (_) {
      if (mounted && _ctrl == c) setState(() => _failed = true);
    }
  }

  void _watch() {
    final VideoPlayerController? c = _ctrl;
    if (!mounted || c == null) return;
    if (c.value.hasError) {
      setState(() => _failed = true);
      return;
    }
    final Duration dur = c.value.duration;
    final bool ended = dur > Duration.zero && c.value.position >= dur;
    if (ended && !_ended) _recordPathCompletion();
    if (ended != _ended || c.value.isPlaying != _playing) {
      setState(() {
        _ended = ended;
        _playing = c.value.isPlaying;
      });
    }
  }

  /// "مساري": the step counts only when a clip really plays to its end.
  void _recordPathCompletion() {
    final String? section = widget.pathSection;
    if (section == null) return;
    PathProgress.recordForActive(PathProgress.videoKind(section));
  }

  Future<void> _togglePlay() async {
    final VideoPlayerController? c = _ctrl;
    if (c == null || !c.value.isInitialized || c.value.hasError) return;
    if (_ended) {
      await c.seekTo(Duration.zero);
      await c.play();
      return;
    }
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      await c.play();
    }
  }

  Future<void> _replay() async {
    final VideoPlayerController? c = _ctrl;
    if (c == null || !c.value.isInitialized) return;
    await c.seekTo(Duration.zero);
    await c.play();
  }

  void _go(int delta) {
    final int next = _index + delta;
    if (next < 0 || next >= widget.clips.length) return;
    setState(() {
      _index = next;
      _failed = false;
      _unavailable = false;
      _ended = false;
    });
    _load();
  }

  void _disposeController() {
    final VideoPlayerController? old = _ctrl;
    _ctrl = null;
    if (old != null) {
      old.removeListener(_watch);
      old.dispose();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VocabClip clip = widget.clips[_index];
    final VideoPlayerController? c = _ctrl;
    final bool ready =
        c != null && c.value.isInitialized && !c.value.hasError && !_failed;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _togglePlay,
                  child: Center(child: _playerArea(clip, c, ready)),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KidFriendlyBigBackButton(
                        label: 'رجوع',
                        accentColor: const Color(0xFFF59E0B),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _badge(clip)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0x99000000),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          // Arabic wording, so the numbers read right to left.
                          '${_index + 1} من ${widget.clips.length}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  color: const Color(0x66000000),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                          child: _navButton(
                        icon: Icons.skip_previous_rounded,
                        label: 'اللي قبله',
                        onTap: _index > 0 ? () => _go(-1) : null,
                      )),
                      Expanded(
                          child: _navButton(
                        icon: Icons.replay_rounded,
                        label: 'من الأول',
                        onTap: ready ? _replay : null,
                      )),
                      Expanded(
                          child: _navButton(
                        icon: Icons.skip_next_rounded,
                        label: 'اللي بعده',
                        onTap: _index < widget.clips.length - 1
                            ? () => _go(1)
                            : null,
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The pair large, the word underneath. Single words show only the word.
  Widget _badge(VocabClip clip) {
    return Container(
      key: const ValueKey<String>('vocab_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xCC0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.accent, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (clip.pair.isNotEmpty)
            Text(
              clip.pair,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          Text(
            clip.word,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: clip.pair.isEmpty ? 20 : 15,
              height: 1.2,
              fontWeight: clip.pair.isEmpty ? FontWeight.bold : FontWeight.w600,
              color: clip.pair.isEmpty ? Colors.white : const Color(0xFFE2E8F0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playerArea(VocabClip clip, VideoPlayerController? c, bool ready) {
    if (_failed || _unavailable) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎬', style: TextStyle(fontSize: 46)),
            const SizedBox(height: 10),
            Text(
              'فيديو «${clip.word}» مش بيتشغل على الجهاز ده دلوقتي.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'جرّب كلمة تانية، ولو كل الفيديوهات مش شغالة قول لبابا أو ماما.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      );
    }
    if (!ready || c == null) {
      return const CircularProgressIndicator(color: Colors.white);
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: c.value.aspectRatio == 0 ? 9 / 16 : c.value.aspectRatio,
          child: VideoPlayer(c),
        ),
        if (_ended)
          const Icon(Icons.replay_circle_filled_rounded,
              size: 84, color: Colors.white70)
        else if (!_playing)
          const Icon(Icons.play_circle_fill_rounded,
              size: 84, color: Colors.white70),
      ],
    );
  }

  Widget _navButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    final bool enabled = onTap != null;
    final Color color = enabled ? Colors.white : Colors.white24;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
