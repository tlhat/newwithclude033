import 'package:flutter/material.dart' hide Text;
import 'package:haneen_kids_vod/core/regional/dialect_text.dart';
import 'package:haneen_kids_vod/features/billing/billing_plans.dart';
import 'package:haneen_kids_vod/features/billing/billing_service.dart';

/// Plans screen. Only reachable from the parent area, behind the parent PIN:
/// from the parental studio, or from the subscription tab after the PIN.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  @override
  void initState() {
    super.initState();
    // Ask Google Play for the real state as soon as a parent opens this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BillingService.instance.refreshStatus();
    });
  }

  Widget _statusBanner(BillingPlan? active) {
    final bool on = active != null;
    final String planTitle = active?.title ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: on ? const Color(0xFF064E3B) : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: on ? const Color(0xFF14B8A6) : Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            on ? '✅ الاشتراك شغال: $planTitle' : '🔒 مفيش اشتراك نشط',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            on
                ? 'المحتوى المدفوع مفتوح على الجهاز ده. التجديد والإلغاء من Google Play.'
                : 'المحتوى المدفوع مقفول على الجهاز ده. اختار باقة من تحت.',
            style: const TextStyle(fontSize: 12.5, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BillingService b = BillingService.instance;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الاشتراك والباقات')),
        body: AnimatedBuilder(
          animation: b,
          builder: (context, _) {
            final BillingPlan? active = b.activePlan;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _statusBanner(active),
                _card(
                  title: 'الخطة المجانية',
                  price: '٠ جنيه',
                  period: '',
                  features: kFreePlanFeatures,
                  current: active == null,
                ),
                for (final BillingPlan p in kBillingPlans)
                  _card(
                    title: p.title,
                    price: b.priceFor(p),
                    period: p.period,
                    badge: p.badge,
                    features: p.features,
                    current: active?.id == p.id,
                    action: active?.id == p.id
                        ? null
                        : ElevatedButton(
                            onPressed: b.buying || b.restoring || !b.storeAvailable
                                ? null
                                : () => b.buy(p.id),
                            child: const Text('اشترك'),
                          ),
                  ),
                if (b.message != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(b.message!, textAlign: TextAlign.center),
                  ),
                if (!b.storeAvailable)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                        'الشراء متاح فقط من النسخة المنشورة على Google Play.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12)),
                  ),
                TextButton.icon(
                  onPressed: b.restoring ? null : () => b.restore(),
                  icon: b.restoring
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.restore_rounded),
                  label: Text(b.restoring
                      ? 'بنسأل Google Play عن اشتراكك…'
                      : 'استرجاع مشترياتي'),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                      'الدفع والتجديد والإلغاء كلهم عن طريق Google Play. تقدر تلغي في أي وقت من إعدادات الاشتراكات في Google Play، والاشتراك بيفضل شغال لحد آخر مدة مدفوعة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _card({
    required String title,
    required String price,
    required String period,
    required List<String> features,
    bool current = false,
    String? badge,
    Widget? action,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: current ? const Color(0xFF14B8A6) : Colors.transparent,
            width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold))),
              if (current) const Text('خطتك الحالية'),
            ]),
            if (badge != null)
              Text(badge, style: const TextStyle(color: Color(0xFFFBBF24))),
            const SizedBox(height: 4),
            Text('$price $period',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final String f in features) Text('• $f'),
            if (action != null) ...[const SizedBox(height: 10), action],
          ],
        ),
      ),
    );
  }
}
