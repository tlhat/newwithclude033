import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/core/security/parent_pin_gate.dart';
import 'package:haneen_kids_vod/features/activities/models/academy_track_lesson_model.dart';
import 'package:haneen_kids_vod/features/activities/models/interactive_educational_story_model.dart';
import 'package:haneen_kids_vod/features/billing/billing_plans.dart';
import 'package:haneen_kids_vod/features/billing/billing_service.dart';
import 'package:haneen_kids_vod/features/billing/plans_screen.dart';
import 'package:haneen_kids_vod/shared/components/app_state_manager.dart';

/// Top-level tab: what the subscription opens, and the parent-only way in.
///
/// Kid-safe: no prices and no buy button on this screen. The child sees what is
/// locked and is told to ask a grown-up; the plans and the purchase itself live
/// behind the parent PIN in [PlansScreen].
class SubscriptionsTab extends StatelessWidget {
  final AppStateManager appState;
  const SubscriptionsTab({super.key, required this.appState});

  static List<AcademyTrackLessonModel> get _paidLessons => [
        for (final l in kHaneenAcademyCurriculum)
          if (l.tierLevel > Entitlements.freeAcademyMaxTier) l
      ];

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
    final List<AcademyTrackLessonModel> paidLessons = _paidLessons;
    final int paidStories =
        kInteractiveOriginalStories.length - Entitlements.freeStoryCount;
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
                      Text(
                        on ? '✅ المحتوى المدفوع مفتوح' : '🔒 المحتوى المدفوع مقفول',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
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
                const SizedBox(height: 16),
                const Text('اللي بيفتح بالاشتراك',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('دروس الأكاديمية: $paidLessons درس (المستويات ٢ و٣ و٤)',
                    style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 4),
                Text('القصص التفاعلية: $paidStories قصة',
                    style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 4),
                const Text('ألعاب الذكاء: كل الألعاب بعد أول ٥ ألعاب',
                    style: TextStyle(fontSize: 14)),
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
