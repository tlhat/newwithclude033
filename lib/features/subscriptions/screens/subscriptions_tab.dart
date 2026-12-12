import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/core/security/parent_pin_gate.dart';
import 'package:haneen_kids_vod/features/activities/models/academy_track_lesson_model.dart';
import 'package:haneen_kids_vod/features/activities/models/interactive_educational_story_model.dart';
import 'package:haneen_kids_vod/features/billing/billing_plans.dart';
import 'package:haneen_kids_vod/features/billing/billing_service.dart';
import 'package:haneen_kids_vod/features/billing/plans_screen.dart';
import 'package:haneen_kids_vod/features/brain_games/games_catalog.dart';
import 'package:haneen_kids_vod/shared/components/app_state_manager.dart';

/// How many academy lessons the subscription opens: every lesson above the
/// free tier.
///
/// Kept as a number on purpose: printing the lesson list itself ("$lessons")
/// shows "Instance of 'AcademyTrackLessonModel'" instead of a count.
int paidAcademyLessonCount() => kHaneenAcademyCurriculum
    .where((AcademyTrackLessonModel l) =>
        l.tierLevel > Entitlements.freeAcademyMaxTier)
    .length;

/// The paid-lessons line, with the real count and the real level numbers read
/// from the curriculum: "دروس الأكاديمية: ١٥ درس (المستويات ٢ و٣ و٤)".
String paidAcademyLessonsLine() {
  final List<int> levels = <int>{
    for (final AcademyTrackLessonModel l in kHaneenAcademyCurriculum)
      if (l.tierLevel > Entitlements.freeAcademyMaxTier) l.tierLevel
  }.toList()
    ..sort();
  final String levelText = levels.map(_arabicDigits).join(' و');
  return 'دروس الأكاديمية: ${_arabicDigits(paidAcademyLessonCount())} درس'
      ' (المستويات $levelText)';
}

/// How many interactive stories the subscription opens: the whole academic
/// catalog minus the free ones.
int paidStoryCount() =>
    AcademicStoriesRepository.defaultCatalog.length -
    Entitlements.freeStoryCount;

/// How many brain games the subscription opens: every card the games hub
/// shows after the free ones.
int paidGameCount() => paidBrainGameCount();

/// The three paid-features lines, in the order the tab shows them.
///
/// Every number is computed from the catalog the app actually locks, so the
/// text can never promise content that is not there.
List<String> paidFeatureLines() => <String>[
      '📚 ${paidAcademyLessonsLine()}',
      '📖 القصص التفاعلية: ${_arabicDigits(paidStoryCount())} '
          '${_countedWord(paidStoryCount(), 'قصة', 'قصص')}',
      '🧠 ألعاب الذكاء: ${_arabicDigits(paidGameCount())} '
          '${_countedWord(paidGameCount(), 'لعبة', 'ألعاب')}',
    ];

/// Arabic counts: 3 to 10 take the plural, everything else the singular.
String _countedWord(int n, String singular, String plural) =>
    n >= 3 && n <= 10 ? plural : singular;

String _arabicDigits(int n) {
  const String western = '0123456789';
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  return n
      .toString()
      .split('')
      .map((String c) {
        final int i = western.indexOf(c);
        return i < 0 ? c : arabic[i];
      })
      .join();
}

/// Top-level tab: what the subscription opens, and the parent-only way in.
///
/// Kid-safe: no prices and no buy button on this screen. The child sees what is
/// locked and is told to ask a grown-up; the plans and the purchase itself live
/// behind the parent PIN in [PlansScreen].
class SubscriptionsTab extends StatelessWidget {
  final AppStateManager appState;
  const SubscriptionsTab({super.key, required this.appState});

  Future<void> _openPlans(BuildContext context) async {
    final bool ok = await askParentPin(context, appState,
        reason:
            'الاشتراك والدفع بيتفتحوا من هنا. اكتب رمز الوالدين (٦ أرقام) للمتابعة.');
    if (!ok || !context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const PlansScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: AnimatedBuilder(
          animation: BillingService.instance,
          builder: (context, _) {
            final BillingService b = BillingService.instance;
            final BillingPlan? plan = b.activePlan;
            final bool on = plan != null;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                const Text('⭐ الاشتراك',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: on ? const Color(0xFF064E3B) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: on ? const Color(0xFF14B8A6) : Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'لمحة عن المحتوى المدفوع',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      for (final String line in paidFeatureLines()) ...[
                        Text(line,
                            style:
                                const TextStyle(fontSize: 14.5, height: 1.5)),
                        const SizedBox(height: 6),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        on
                            ? 'الاشتراك شغال على الجهاز ده، وكل القصص والألعاب والدروس مفتوحة.'
                            : 'ده جزء من الاشتراك. اطلب من ماما أو بابا يفتحوه لك.',
                        style: const TextStyle(
                            fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('المجاني لكل الأطفال',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'أول ${Entitlements.freeStoryCount} قصص تفاعلية، وأول '
                  '${Entitlements.freeGameCount} ألعاب ذكاء، ودروس المستوى الأول '
                  'في الأكاديمية.',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () => _openPlans(context),
                  icon: const Icon(Icons.lock_open_rounded),
                  label: const Text('إدارة الاشتراك (للأهل فقط)'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'الباقات والأسعار والدفع كلهم جوه الشاشة اللي بتتفتح بالرمز السري، '
                  'والدفع والتجديد والإلغاء عن طريق Google Play.',
                  style: TextStyle(fontSize: 12, color: Colors.white60),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
