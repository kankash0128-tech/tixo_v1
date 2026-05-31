import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../services/purchase_service.dart';
import '../services/sound_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            // ── Sound Section ──────────────────────────────────────────────
            _SectionHeader(title: 'AUDIO'),
            _SoundToggleTile(),
            _HapticsTile(),

            const SizedBox(height: 8),

            // ── Purchases Section ──────────────────────────────────────────
            _SectionHeader(title: 'PURCHASES'),
            _RestorePurchasesTile(),

            const SizedBox(height: 8),

            // ── About Section ──────────────────────────────────────────────
            _SectionHeader(title: 'ABOUT'),
            _SettingsTile(
              icon: Icons.shield_outlined,
              iconColor: AppColors.playerO,
              title: 'Privacy Policy',
              subtitle: 'No data collected · Fully offline',
              onTap: () => _showPrivacyPolicy(context),
            ),
            _SettingsTile(
              icon: Icons.star_outline_rounded,
              iconColor: AppColors.accent,
              title: 'Rate Tixo',
              subtitle: 'Enjoying the game? Leave a review!',
              onTap: () => _showRateDialog(context),
            ),
            _AppVersionTile(),

            const SizedBox(height: 32),
          ]
              .animate(interval: 60.ms)
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.15, end: 0),
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tixo does not collect, store, or share any personal data.\n\n'
              'The app works fully offline. No analytics, advertising trackers, '
              'or third-party SDKs are used to identify you.\n\n'
              'Ads shown are served by Google AdMob with child-directed '
              'settings enabled (COPPA compliant). AdMob may collect limited '
              'non-personal data for ad delivery — see Google\'s privacy policy '
              'for details.\n\n'
              'Purchase receipts are processed by Google Play. We do not store '
              'payment information.',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 13,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Last updated: May 2026',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showRateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '⭐ Rate Tixo',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Tap OK to open Tixo\'s Play Store page and leave a rating. '
          'It really helps!',
          style: TextStyle(color: AppColors.textDark, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('LATER',
                style: TextStyle(color: AppColors.textMid, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Replace with your actual Play Store URL
              // launchUrl(Uri.parse('market://details?id=com.tixo.app'));
            },
            child: Text('RATE NOW',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.textLight,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

// ─── Generic settings tile ────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cellBorder, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Icon bubble
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: AppColors.textLight,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Trailing widget or chevron
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.textLight, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Sound toggle tile ────────────────────────────────────────────────────────

class _SoundToggleTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<SoundService>(
      builder: (context, sound, _) {
        return _SettingsTile(
          icon: sound.isEnabled
              ? Icons.volume_up_rounded
              : Icons.volume_off_rounded,
          iconColor: sound.isEnabled ? AppColors.primary : AppColors.textLight,
          title: 'Sound Effects',
          subtitle: sound.isEnabled ? 'On — tap, win, timer sounds' : 'Off',
          trailing: _AnimatedSwitch(
            value: sound.isEnabled,
            onChanged: (val) {
              HapticFeedback.selectionClick();
              sound.setSoundEnabled(val);
            },
          ),
        );
      },
    );
  }
}

// ─── Haptics toggle tile ──────────────────────────────────────────────────────

class _HapticsTile extends StatefulWidget {
  @override
  State<_HapticsTile> createState() => _HapticsTileState();
}

class _HapticsTileState extends State<_HapticsTile> {
  // Haptics is always on for now (no separate toggle in services yet)
  // This is a UI placeholder — can be wired to HapticsService later
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return _SettingsTile(
      icon: _enabled
          ? Icons.vibration_rounded
          : Icons.phonelink_erase_rounded,
      iconColor: _enabled ? AppColors.accent : AppColors.textLight,
      title: 'Haptic Feedback',
      subtitle: _enabled ? 'On — vibration on moves & wins' : 'Off',
      trailing: _AnimatedSwitch(
        value: _enabled,
        onChanged: (val) {
          HapticFeedback.selectionClick();
          setState(() => _enabled = val);
          // TODO: wire to HapticsService when added
        },
      ),
    );
  }
}

// ─── Restore purchases tile ───────────────────────────────────────────────────

class _RestorePurchasesTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<PurchaseService>(
      builder: (context, purchase, _) {
        final hasPremium    = purchase.isPremium;
        final hasNoAds      = purchase.isAdsRemoved;

        return _SettingsTile(
          icon: Icons.restore_rounded,
          iconColor: AppColors.playerO,
          title: 'Restore Purchases',
          subtitle: hasPremium
              ? '✓ Premium unlocked'
              : hasNoAds
                  ? '✓ Ads removed'
                  : 'Tap to restore previous purchases',
          onTap: purchase.isLoading
              ? null
              : () async {
                  HapticFeedback.selectionClick();
                  await purchase.restorePurchases();
                  if (context.mounted) {
                    final msg = purchase.isPremium
                        ? 'Premium restored! ✓'
                        : 'No purchases found.';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(msg,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        backgroundColor: AppColors.surface,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }
                },
          trailing: purchase.isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                )
              : null,
        );
      },
    );
  }
}

// ─── App version tile ─────────────────────────────────────────────────────────

class _AppVersionTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SettingsTile(
      icon: Icons.info_outline_rounded,
      iconColor: AppColors.textMid,
      title: 'App Version',
      subtitle: 'Tixo v1.0.0',
    );
  }
}

// ─── Animated switch (custom styled) ─────────────────────────────────────────

class _AnimatedSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _AnimatedSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: 50,
        height: 28,
        decoration: BoxDecoration(
          color: value ? AppColors.primary : AppColors.cellEmpty,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.cellBorder,
            width: 1.5,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: value ? Colors.white : AppColors.textLight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(target: value ? 1 : 0)
        .scaleXY(begin: 1, end: 1.04, duration: 120.ms)
        .then()
        .scaleXY(begin: 1.04, end: 1, duration: 80.ms);
  }
}
