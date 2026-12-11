import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/core/regional/dialect_pack.dart';
import 'package:haneen_kids_vod/core/security/parent_pin_gate.dart';
import 'package:haneen_kids_vod/features/billing/plans_screen.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'level_check_screen.dart';
import 'package:haneen_kids_vod/features/home/path_progress.dart';
import 'package:haneen_kids_vod/features/home/path_sections.dart';
import 'package:haneen_kids_vod/features/home/path_target.dart';

class PathStep {
  final String id;
  final String emoji;
  final String title;
  final String hint;

  /// Tab index in the main shell: 0 stories, 1 academy, 2 games.
  /// A video-section step opens its own screen, so its [tab] is -1.
  final int tab;
  final String? trackId;
  final int? gameIndex;

  /// One of [PathVideoSections] when the step opens a video section.
  final String? section;

  PathStep(this.id, this.emoji, this.title, this.hint, this.tab,
      {this.trackId, this.gameIndex, this.section});
  PathTarget get target =>
      PathTarget(tab, trackId: trackId, gameIndex: gameIndex);

  bool get isVideo => section != null;

  /// What has to happen for this step to count as done today.
  String get progressKind =>
      isVideo ? PathProgress.videoKind(section!) : PathProgress.kindForTab(tab);
}

/// "مساري": a short daily plan chosen from the child's age.
///
/// The plan mixes the academy tracks and the games with the five video
/// sections, in the order a child learns them: the Arabic letters first, then
/// words, then the Egyptian sentences, and the long vowels (المدود) with the
/// reading ages.
class MyPathPlan {
  static int ageOf(String age) {
    final String digits = age.replaceAllMapped(
        RegExp(r'[٠-٩]'), (m) => (m[0]!.codeUnitAt(0) - 0x0660).toString());
    return int.tryParse(RegExp(r'\d+').firstMatch(digits)?.group(0) ?? '') ?? 5;
  }

  static String groupName(int age) =>
      age <= 4 ? 'من ٣ إلى ٤ سنين' : (age <= 6 ? 'من ٥ إلى ٦ سنين' : '٧ سنين وأكتر');

  /// The custom path is part of the subscription. The one-day free trial is a
  /// Google Play free-trial offer on the plan, so a running trial is simply an
  /// active subscription here: nothing about the trial is stored on the phone,
  /// and a child cannot reset it by reinstalling.
  static bool get locked => !Entitlements.subscribed.value;

  static List<PathStep> stepsFor(int age) {
    if (age <= 4) {
      return [
        PathStep('s1', '📖', 'قصة قصيرة', 'اسمع قصة وشوف الرسومات', 0),
        PathStep('v1', '🔤', 'حروف عربي بالفيديو',
            'حرف واحد في كل مقطع، بصوت مصري', -1,
            section: PathVideoSections.arabicLetters),
        PathStep('v2', '🧸', 'كلمات بالفيديو', 'كلمة وصورة، والكلمة مكتوبة', -1,
            section: PathVideoSections.words),
        PathStep('a2', '🌈', 'ألوان وأشكال', 'سمّي الألوان والأشكال', 1,
            trackId: 'colors_shapes'),
        PathStep('g1', '🧩', 'لعبة صور وأصوات', 'طابق الصورة بالصوت', 2,
            gameIndex: 8),
        PathStep('s2', '🌙', 'قصة هادئة', 'ختام لطيف لليوم', 0),
      ];
    }
    if (age <= 6) {
      return [
        PathStep('a1', '🔤', 'درس الحروف', 'حرف جديد وكلمات بيه', 1,
            trackId: 'arabic_letters'),
        PathStep('v1', '🔤', 'حروف عربي بالفيديو', 'كل الحروف بأصواتها', -1,
            section: PathVideoSections.arabicLetters),
        PathStep('v2', '🅰️', 'حروف إنجليزي بالفيديو',
            'الحرف الكبير والصغير وكلمة بيه', -1,
            section: PathVideoSections.englishLetters),
        PathStep('v3', '🗣️', 'جمل مصرية بالفيديو', 'جملة بيقولها كل يوم', -1,
            section: PathVideoSections.phrases),
        PathStep('g1', '🔢', 'لعبة الأرقام', 'عدّ وجمّع', 2, gameIndex: 4),
        PathStep('s1', '📖', 'قصة', 'اقرا واسمع واتعلم', 0),
      ];
    }
    return [
      PathStep('a1', '📚', 'درس اليوم', 'كلمات وجمل أطول', 1,
          trackId: 'vocabulary'),
      PathStep('v1', '📖', 'المدود بالفيديو', 'الحرف مع المد والكلمة', -1,
          section: PathVideoSections.madd),
      PathStep('v2', '🧸', 'كلمات بالفيديو', 'كلمات من حياة الطفل', -1,
          section: PathVideoSections.words),
      PathStep('v3', '🗣️', 'جمل مصرية بالفيديو', 'جملة كاملة بيقولها لوحده', -1,
          section: PathVideoSections.phrases),
      PathStep('g1', '🧠', 'تحدّي ذكاء', 'نمط وتصنيف ومختلف', 2, gameIndex: 2),
      PathStep('s1', '📖', 'قصة وأسئلة', 'اقرا وجاوب', 0),
    ];
  }
}

class MyPathScreen extends StatefulWidget {
  final AppStateManager appState;
  final void Function(int tab) onGoToTab;
  const MyPathScreen(
      {super.key, required this.appState, required this.onGoToTab});

  @override
  State<MyPathScreen> createState() => _MyPathScreenState();
}

class _MyPathScreenState extends State<MyPathScreen> {
  List<bool> _flags = const <bool>[];

  String get _childId => widget.appState.currentAccount!.activeChild.id;

  @override
  void initState() {
    super.initState();
    _load();
    HintVoiceService.instance.play('hint_my_path', oncePerSession: true);
    if (!MyPathPlan.locked && !widget.appState.levelCheckDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => LevelCheckScreen(appState: widget.appState)));
      });
    }
  }

  Future<void> _load() async {
    final int age =
        MyPathPlan.ageOf(widget.appState.currentAccount!.activeChild.age);
    final List<String> kinds = MyPathPlan.stepsFor(age)
        .map((PathStep s) => s.progressKind)
        .toList();
    final Map<String, int> counts =
        await PathProgress.countsToday(_childId, kinds: kinds);
    final List<bool> flags = PathProgress.doneFlagsForKinds(kinds, counts);
    if (mounted) setState(() => _flags = flags);
  }

  /// The path opens only with the subscription, so a parent needs a way in
  /// from here. The PIN comes first, then the plans: no price ever shows on a
  /// child's screen.
  Future<void> _openPlansAsParent() async {
    final bool ok = await askParentPin(context, widget.appState,
        reason:
            'المسار المخصص بيتفتح بالاشتراك. اكتب رمز الوالدين (٦ أرقام) للمتابعة.');
    if (!ok || !mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PlansScreen()));
    if (!mounted) return;
    await _load();
    if (!widget.appState.levelCheckDone) {
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => LevelCheckScreen(appState: widget.appState)));
    }
  }

  Widget _lockedView(BuildContext context) {
    final Color muted =
        Theme.of(context).colorScheme.onSurface.withOpacity(0.7);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مساري 🧭')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('🔒', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 10),
              const Text('المسار المخصص جوه الاشتراك',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(
                  'خطة النهاردة بتتظبط على سن طفلك ومستواه. اطلب من ماما أو بابا يفتحوهالك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: muted)),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                key: const ValueKey<String>('path_parent_plans'),
                onPressed: _openPlansAsParent,
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('الأهل: الباقات والاشتراك'),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _planView() {
    final child = widget.appState.currentAccount!.activeChild;
    final int age = MyPathPlan.ageOf(child.age);
    final List<PathStep> steps = MyPathPlan.stepsFor(age);
    final List<bool> flags = _flags.length == steps.length
        ? _flags
        : List<bool>.filled(steps.length, false);
    final int doneCount = flags.where((d) => d).length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مساري 🧭')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('خطة النهاردة يا ${child.name} (${MyPathPlan.groupName(age)})',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
                value: steps.isEmpty ? 0 : doneCount / steps.length,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 4),
            Text('$doneCount من ${steps.length}'),
            const SizedBox(height: 12),
            for (int si = 0; si < steps.length; si++)
              Card(
                child: ListTile(
                  leading:
                      Text(steps[si].emoji, style: const TextStyle(fontSize: 28)),
                  title: Text(steps[si].title,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(steps[si].hint),
                  trailing: flags[si]
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.play_circle_fill_rounded),
                  onTap: () async {
                    // Only go there. It is marked done when really finished.
                    if (!mounted) return;
                    final PathStep step = steps[si];
                    if (step.isVideo) {
                      final bool opened =
                          await PathVideoSections.open(context, step.section!);
                      if (!opened || !mounted) return;
                      await _load();
                      return;
                    }
                    Navigator.of(context).pop();
                    PathTarget.pending.value = step.target;
                    widget.onGoToTab(step.tab);
                  },
                ),
              ),
            if (doneCount >= steps.length)
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                    DialectPacks.t('path.allDone',
                        '🎉 خلصت خطة النهاردة! برافو يا بطل'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Entitlements.subscribed,
      builder: (context, subscribed, _) =>
          subscribed ? _planView() : _lockedView(context),
    );
  }
}
