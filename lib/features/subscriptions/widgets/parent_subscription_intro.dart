import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/billing/plans_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The welcome message a parent reads once, when the app opens for the first
/// time after the family is set up.
///
/// It is written for the parent, not for the child: it lists what the
/// subscription opens and carries one button straight to the plans. It shows no
/// price and buys nothing. The plans, the prices and the payment all live in
/// [PlansScreen], which only opens with the parent PIN, so the child's screen
/// keeps saying "اسأل ماما أو بابا".
class ParentSubscriptionIntro {
  static const String seenKey = 'parent_subscription_intro_seen_v1';

  static Future<bool> hasBeenSeen() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return p.getBool(seenKey) ?? false;
  }

  static Future<void> markSeen() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setBool(seenKey, true);
  }

  /// Shows it only when it has never been shown, and remembers that it was.
  /// Called once from the main shell right after the parent enters the PIN.
  static Future<void> maybeShowOnce(BuildContext context) async {
    if (await hasBeenSeen()) return;
    if (!context.mounted) return;
    await show(context);
    await markSeen();
  }

  static const List<List<String>> _features = <List<String>>[
    <String>['📚', 'دروس الأكاديمية كلها بعد المستوى الأول'],
    <String>['📖', 'القصص التفاعلية كلها بعد أول ٣ قصص'],
    <String>['🧩', 'ألعاب الذكاء كلها بعد أول ٥ ألعاب'],
    <String>['🧭', 'المسار المخصص: خطة النهاردة على سن طفلك'],
    <String>['🎬', 'أقسام الفيديو (حروف عربي وإنجليزي، جمل، مدود، كلمات)'],
    <String>['🔄', 'استرجاع الاشتراك على أي موبايل بنفس حساب جوجل'],
  ];

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1B4B),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text('👋 أهلاً بيكم في حنين كيدز',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text('رسالة للأهل: دي الحاجات اللي الاشتراك بيفتحها.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.white70)),
                ),
                const SizedBox(height: 14),
                for (final List<String> f in _features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f[0], style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(f[1],
                              style: const TextStyle(
                                  fontSize: 13.5, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                const Text(
                  'الباقات والأسعار والدفع كلهم جوه شاشة محمية برمز الوالدين، '
                  'ومفيش أي شراء بيحصل من غير موافقتكم. الدفع والتجديد والإلغاء '
                  'عن طريق Google Play.',
                  style: TextStyle(fontSize: 12, color: Colors.white60),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    key: const ValueKey<String>('parent_intro_open_plans'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const PlansScreen()));
                    },
                    icon: const Icon(Icons.workspace_premium_rounded),
                    label: const Text('شوف الباقات',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('بعدين',
                        style: TextStyle(color: Colors.white70)),
                  ),
                ),
                const Center(
                  child: Text(
                    'تقدر تقرا الرسالة دي تاني من ركن الوالدين ← ضوابط الطفل ← مزايا الاشتراك.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.white38),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps the main shell in the real app entry and shows the message above once,
/// after the first frame.
///
/// It sits on the route that hands over to the shell, not inside the shell, so
/// the message appears exactly once per family, right after the parent enters
/// the PIN, and never again on later launches.
class FirstRunParentMessageGate extends StatefulWidget {
  final Widget child;
  const FirstRunParentMessageGate({super.key, required this.child});

  @override
  State<FirstRunParentMessageGate> createState() =>
      _FirstRunParentMessageGateState();
}

class _FirstRunParentMessageGateState extends State<FirstRunParentMessageGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ParentSubscriptionIntro.maybeShowOnce(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
