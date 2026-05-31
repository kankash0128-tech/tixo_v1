/// Tixo Purchase Service
///
/// Manages all Google Play Billing interactions:
///   - kProductPremium   : one-time unlock for 5×5, 7×7 & Tournament ($1.99)
///   - kProductRemoveAds : one-time "remove ads" purchase ($0.99)
///
/// Usage:
///   final svc = PurchaseService();
///   await svc.init();
///   svc.buyPremium();
///   svc.buyRemoveAds();
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Product IDs — must match Play Console exactly ───────────────────────────
const String kProductPremium   = 'tixo_premium_unlock';  // 5×5, 7×7, Tournament
const String kProductRemoveAds = 'tixo_remove_ads';      // removes interstitial ads

// ─── SharedPreferences keys ───────────────────────────────────────────────────
const String _kPrefPremium   = 'pref_premium_unlocked';
const String _kPrefRemoveAds = 'pref_remove_ads';

class PurchaseService extends ChangeNotifier {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // ── State ─────────────────────────────────────────────────────────────────
  bool _isPremium   = false;
  bool _isAdsRemoved = false;
  bool _isAvailable = false;
  bool _isLoading   = false;
  String? _errorMessage;

  List<ProductDetails> _products = [];

  bool get isPremium    => _isPremium;
  bool get isAdsRemoved => _isAdsRemoved || _isPremium; // premium also removes ads
  bool get isAvailable  => _isAvailable;
  bool get isLoading    => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ProductDetails> get products => _products;

  ProductDetails? get premiumProduct =>
      _products.where((p) => p.id == kProductPremium).firstOrNull;

  ProductDetails? get removeAdsProduct =>
      _products.where((p) => p.id == kProductRemoveAds).firstOrNull;

  // ── Initialise (call once from main or provider) ──────────────────────────

  Future<void> init() async {
    // Load cached entitlements first (instant UI, no network needed)
    await _loadFromPrefs();

    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('[PurchaseService] Store not available');
      return;
    }

    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );

    await _loadProducts();
    await _restorePurchases();
  }

  Future<void> _loadProducts() async {
    final response = await _iap.queryProductDetails({
      kProductPremium,
      kProductRemoveAds,
    });

    if (response.error != null) {
      _errorMessage = response.error!.message;
      debugPrint('[PurchaseService] Product query error: $_errorMessage');
    }

    _products = response.productDetails;
    notifyListeners();
  }

  // ── Purchases ─────────────────────────────────────────────────────────────

  Future<void> buyPremium() async {
    final product = premiumProduct;
    if (product == null) {
      _errorMessage = 'Premium product not found. Check Play Console setup.';
      notifyListeners();
      return;
    }
    _purchase(product);
  }

  Future<void> buyRemoveAds() async {
    final product = removeAdsProduct;
    if (product == null) {
      _errorMessage = 'Remove Ads product not found. Check Play Console setup.';
      notifyListeners();
      return;
    }
    _purchase(product);
  }

  void _purchase(ProductDetails product) {
    final param = PurchaseParam(productDetails: product);
    _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    _isLoading = true;
    notifyListeners();
    await _restorePurchases();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _restorePurchases() async {
    await _iap.restorePurchases();
  }

  // ── Purchase stream handler ───────────────────────────────────────────────

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndGrant(purchase);
        case PurchaseStatus.pending:
          _isLoading = true;
        case PurchaseStatus.error:
          _isLoading = false;
          _errorMessage = purchase.error?.message ?? 'Purchase failed';
        case PurchaseStatus.canceled:
          _isLoading = false;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
    notifyListeners();
  }

  Future<void> _verifyAndGrant(PurchaseDetails purchase) async {
    // In production: verify receipt server-side before granting.
    // For a simple offline game, client-side grant is acceptable for launch.
    _isLoading = false;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();

    if (purchase.productID == kProductPremium) {
      _isPremium = true;
      await prefs.setBool(_kPrefPremium, true);
    } else if (purchase.productID == kProductRemoveAds) {
      _isAdsRemoved = true;
      await prefs.setBool(_kPrefRemoveAds, true);
    }
  }

  // ── Persistence ───────────────────────────────────────────────────────────

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium    = prefs.getBool(_kPrefPremium)   ?? false;
    _isAdsRemoved = prefs.getBool(_kPrefRemoveAds) ?? false;
    notifyListeners();
  }

  // ── Cleanup ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
