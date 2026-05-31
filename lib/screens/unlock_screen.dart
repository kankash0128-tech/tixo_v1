import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../services/purchase_service.dart';
import '../services/sound_service.dart';

/// Shown when a user taps a locked feature (5×5, 7×7, or Tournament).
/// Offers both: Premium Unlock (all features) AND Remove Ads as separate IAP.
class UnlockScreen extends StatelessWidget {
  /// Which feature triggered this paywall — shown in the headline copy.
  final String featureName;

  const UnlockScreen({super.key, required this.featureName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Consumer<PurchaseService>(
          builder: (context, purchase, _) {
            // If user just bought, pop back automatically
            if (purchase.isPremium) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) Navigator.of(context).pop();
              });
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),

                  // ── Close button ──────────────────────────────────────────
                  Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.cellEmpty,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 200.ms),

                  const Spacer(),

                  // ── Crown illustration ────────────────────────────────────
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.accent.withValues(alpha: 0.25),
                            AppColors.accent.withValues(alpha: 0.04),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.25),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('👑', style: TextStyle(fontSize: 46)),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1, 1),
                          duration: 600.ms,
                          curve: Curves.elasticOut,
                        )
                        .fadeIn(duration: 300.ms),
                  ),

                  const SizedBox(height: 24),

                  // ── Headline ──────────────────────────────────────────────
                  Text(
                    'Unlock $featureName',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ).animate(delay: 150.ms).fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 8),

                  Text(
                    'Go Premium to unlock all grid sizes and Tournament mode — forever.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMid,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 300.ms),

                  const SizedBox(height: 28),

                  // ── Feature checklist ─────────────────────────────────────
                  _FeatureList()
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.15, end: 0),

                  const Spacer(),

                  // ── Error message ─────────────────────────────────────────
                  if (purchase.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.danger.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        purchase.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── Primary CTA — Premium ─────────────────────────────────
                  _PremiumButton(purchase: purchase),

                  const SizedBox(height: 12),

                  // ── Secondary CTA — Remove Ads only ──────────────────────
                  _RemoveAdsButton(purchase: purchase),

                  const SizedBox(height: 8),

                  // ── Restore link ──────────────────────────────────────────
                  TextButton(
                    onPressed: purchase.isLoading
                        ? null
                        : () {
                            SoundService.instance.playButton();
                            purchase.restorePurchases();
                          },
                    child: Text(
                      'Restore Purchases',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Feature checklist ────────────────────────────────────────────────────────

class _FeatureList extends StatelessWidget {
  static const _features = [
    (Icons.grid_on_rounded,      '5×5 Grid — more challenge'),
    (Icons.grid_3x3_rounded,     '7×7 Grid — ultimate challenge'),
    (Icons.emoji_events_rounded, 'Tournament Mode — multi-round'),
    (Icons.volume_off_rounded,   'No Ads — ad-free forever'),
    (Icons.all_inclusive_rounded,'All future features, free'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cellBorder, width: 1),
      ),
      child: Column(
        children: _features
            .asMap()
            .entries
            .map(
              (e) => Padding(
                padding: EdgeInsets.only(
                    top: e.key == 0 ? 0 : 10),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(e.value.$1,
                          color: AppColors.primary, size: 16),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      e.value.$2,
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.check_circle_rounded,
                        color: AppColors.success, size: 18),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─── Premium buy button ───────────────────────────────────────────────────────

class _PremiumButton extends StatelessWidget {
  final PurchaseService purchase;
  const _PremiumButton({required this.purchase});

  @override
  Widget build(BuildContext context) {
    final product  = purchase.premiumProduct;
    final price    = product?.price ?? '…';
    final loading  = purchase.isLoading;

    return GestureDetector(
      onTap: loading
          ? null
          : () {
              SoundService.instance.playButton();
              purchase.buyPremium();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 58,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: loading
                ? [AppColors.textLight, AppColors.textLight]
                : [AppColors.primary, const Color(0xFFFF9560)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: loading
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.40),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('👑', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Text(
                      'GO PREMIUM  ·  $price',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
        ),
      )
          .animate(delay: 300.ms)
          .fadeIn(duration: 300.ms)
          .slideY(begin: 0.2, end: 0),
    );
  }
}

// ─── Remove Ads only button ───────────────────────────────────────────────────

class _RemoveAdsButton extends StatelessWidget {
  final PurchaseService purchase;
  const _RemoveAdsButton({required this.purchase});

  @override
  Widget build(BuildContext context) {
    final product = purchase.removeAdsProduct;
    final price   = product?.price ?? '…';
    final loading = purchase.isLoading;

    return GestureDetector(
      onTap: loading
          ? null
          : () {
              SoundService.instance.playButton();
              purchase.buyRemoveAds();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cellBorder, width: 1.5),
        ),
        child: Center(
          child: Text(
            '🚫 Remove Ads Only  ·  $price',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      )
          .animate(delay: 380.ms)
          .fadeIn(duration: 300.ms),
    );
  }
}
