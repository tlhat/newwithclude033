import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haneen_kids_vod/features/billing/billing_plans.dart';

/// Subscriptions through Google Play Billing only. No server, no card data in
/// the app: Google handles payment, renewal and cancellation.
///
/// The entitlement is kept on the phone as "plan id + valid until". Every
/// launch asks Google Play about the active subscriptions; each answer renews
/// a 3-day local window, so a cancelled or expired subscription stops counting
/// once the window runs out and a short offline period does not lock a paying
/// parent out. The content locks follow this through `Entitlements`.
class BillingService extends ChangeNotifier {
  BillingService._();
  static final BillingService instance = BillingService._();

  static const String _kPlan = 'billing_plan_id';
  static const String _kUntil = 'billing_valid_until_ms';
  static const Duration _grace = Duration(days: 3);

  /// How long we wait for Google Play to answer a restore before deciding.
  static const int _playWaitSteps = 20;
  static const Duration _playWaitStep = Duration(milliseconds: 250);

  SharedPreferences? _prefs;
  InAppPurchase? _iap;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool storeAvailable = false;
  bool loading = false;
  bool buying = false;
  bool restoring = false;
  String? message;
  final Map<String, ProductDetails> products = <String, ProductDetails>{};

  /// The active plan id, or null (free plan).
  String? get activePlanId {
    final SharedPreferences? p = _prefs;
    if (p == null) return null;
    final String? id = p.getString(_kPlan);
    final int until = p.getInt(_kUntil) ?? 0;
    if (id == null || DateTime.now().millisecondsSinceEpoch > until) return null;
    return id;
  }

  bool get isSubscribed => activePlanId != null;

  /// The active plan, when the stored id is one of ours.
  BillingPlan? get activePlan {
    final String? id = activePlanId;
    if (id == null) return null;
    for (final BillingPlan p in kBillingPlans) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Child profiles allowed: 3 on the family plan, 1 otherwise.
  int get maxChildProfiles {
    final String? id = activePlanId;
    for (final BillingPlan p in kBillingPlans) {
      if (p.id == id) return p.maxChildren;
    }
    return 1;
  }

  String priceFor(BillingPlan plan) =>
      products[plan.id]?.price ?? plan.fallbackPrice;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    if (kIsWeb || !Platform.isAndroid) return;
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
    try {
      _iap = InAppPurchase.instance;
      storeAvailable = await _iap!.isAvailable();
      _sub ??= _iap!.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) {
          message = 'حصلت مشكلة في الاتصال بـ Google Play.';
          buying = false;
          restoring = false;
          notifyListeners();
        },
      );
      if (storeAvailable) {
        await loadProducts();
        await _askPlay();
      }
    } catch (_) {
      storeAvailable = false;
    }
    notifyListeners();
  }

  Future<void> loadProducts() async {
    final InAppPurchase? iap = _iap;
    if (iap == null) return;
    loading = true;
    notifyListeners();
    try {
      final ProductDetailsResponse r =
          await iap.queryProductDetails(kBillingProductIds);
      products
        ..clear()
        ..addEntries(r.productDetails.map((d) => MapEntry(d.id, d)));
      if (products.isEmpty) {
        message = 'الباقات لسه مش متاحة على Google Play.';
      }
    } catch (_) {
      message = 'تعذر تحميل الباقات من Google Play.';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> buy(String planId) async {
    final InAppPurchase? iap = _iap;
    if (!kBillingProductIds.contains(planId)) {
      message = 'الباقة دي مش معروفة في التطبيق.';
      notifyListeners();
      return;
    }
    if (activePlanId == planId) {
      message = 'انت مشترك في الباقة دي بالفعل.';
      notifyListeners();
      return;
    }
    final ProductDetails? d = products[planId];
    if (d == null || iap == null) {
      message = 'الباقة مش متاحة حاليًا على Google Play.';
      notifyListeners();
      return;
    }
    buying = true;
    message = null;
    notifyListeners();
    try {
      await iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: d));
    } catch (_) {
      buying = false;
      message = 'تعذر بدء الشراء.';
      notifyListeners();
    }
  }

  /// Restore from the parent area: asks Google Play, then says clearly what
  /// happened.
  Future<void> restore() async {
    if (_iap == null) {
      message = 'استرجاع الاشتراك بيشتغل من نسخة Google Play بس.';
      notifyListeners();
      return;
    }
    restoring = true;
    message = null;
    notifyListeners();
    await _askPlay();
    restoring = false;
    message = isSubscribed
        ? 'تم استرجاع الاشتراك. المحتوى المدفوع مفتوح على الجهاز ده.'
        : 'مفيش اشتراك نشط على حساب Google اللي على الجهاز ده. لو الاشتراك على حساب تاني، سجّل الدخول بيه في Google Play وجرّب تاني.';
    notifyListeners();
  }

  /// Quiet refresh, used when the parent opens the plans screen.
  Future<void> refreshStatus() async {
    if (_iap == null) return;
    await _askPlay();
    notifyListeners();
  }

  /// Asks Google Play for the current subscriptions and gives the answer a
  /// moment to arrive on the purchase stream.
  Future<void> _askPlay() async {
    final InAppPurchase? iap = _iap;
    if (iap == null) return;
    try {
      await iap.restorePurchases();
      for (int i = 0; i < _playWaitSteps && !isSubscribed; i++) {
        await Future<void>.delayed(_playWaitStep);
      }
    } catch (_) {}
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final PurchaseDetails p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          message = 'العملية قيد المعالجة عند Google Play.';
          break;
        case PurchaseStatus.error:
          buying = false;
          restoring = false;
          message = 'العملية ما تمتش.';
          break;
        case PurchaseStatus.canceled:
          buying = false;
          restoring = false;
          message = 'اتلغت العملية.';
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (kBillingProductIds.contains(p.productID)) {
            await _prefs?.setString(_kPlan, p.productID);
            await _prefs?.setInt(_kUntil,
                DateTime.now().add(_grace).millisecondsSinceEpoch);
            buying = false;
            message = 'الاشتراك شغال. شكرًا لك 💛';
          }
          break;
      }
      if (p.pendingCompletePurchase) {
        try {
          await _iap?.completePurchase(p);
        } catch (_) {}
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
