import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/billing/billing_plans.dart';

void main() {
  test('the product ids match the Play Console subscriptions exactly', () {
    expect(kBillingProductIds, <String>{
      'haneen_monthly',
      'haneen_quarterly',
      'haneen_annual',
      'haneen_family_annual',
    });
    expect(kPlanMonthly, 'haneen_monthly');
    expect(kPlanQuarterly, 'haneen_quarterly');
    expect(kPlanAnnual, 'haneen_annual');
    expect(kPlanFamilyAnnual, 'haneen_family_annual');
  });

  test('only the family plan allows three child profiles', () {
    for (final BillingPlan p in kBillingPlans) {
      expect(p.maxChildren, p.id == kPlanFamilyAnnual ? 3 : 1);
    }
  });
}
