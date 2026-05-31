import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';
import '../services/sound_service.dart';
import '../widgets/tixo_button.dart';
import 'game_config_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // ── Top bar: sound quick-toggle + settings ──
              _TopBar(),
              const SizedBox(height: 24),
              // ── Logo ──
              _Logo(),
              const SizedBox(height: 28),
              // ── Timer ring decoration ──
              _TimerDecoration(),
              const SizedBox(height: 28),
              // ── Buttons ──
              _MenuButtons(),
              const Spacer(),
              // ── Footer ──
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snap) {
                  final version = snap.hasData
                      ? 'v${snap.data!.version}'
                      : 'v1.0';
                  return Text(
                    version,
                    style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Top bar (sound quick-toggle + settings) ─────────────────────────────────────

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<SoundService>(
      builder: (context, sound, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Sound quick-toggle
            _IconBtn(
              icon: sound.isEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              color: sound.isEnabled ? AppColors.primary : AppColors.textLight,
              tooltip: sound.isEnabled ? 'Mute sounds' : 'Unmute sounds',
              onTap: () => sound.toggleSound(),
            ),
            const SizedBox(width: 8),
            // Settings
            _IconBtn(
              icon: Icons.settings_rounded,
              color: AppColors.textLight,
              tooltip: 'Settings',
              onTap: () {
                SoundService.instance.playButton();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
        );
      },
    ).animate(delay: 100.ms).fadeIn(duration: 300.ms);
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _IconBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cellBorder, width: 1),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return Image.asset(
      'assets/images/logo.png',
      width: screenW * 0.88,
      fit: BoxFit.contain,
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.2, end: 0, curve: Curves.easeOut);
  }
}

class _TimerDecoration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _miniCell('✕', AppColors.playerXBg, AppColors.playerX),
        const SizedBox(width: 12),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.4),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'X O',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(begin: 1, end: 1.05, duration: 1200.ms, curve: Curves.easeInOut),
        const SizedBox(width: 12),
        _miniCell('◯', AppColors.playerOBg, AppColors.playerO),
      ],
    );
  }

  Widget _miniCell(String symbol, Color bg, Color fg) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg, width: 2),
      ),
      child: Center(
        child: Text(
          symbol,
          style: TextStyle(
            color: fg,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _MenuButtons extends StatelessWidget {
  void _navigateTo(BuildContext context, GameMode mode, bool isTournament) {
    SoundService.instance.playButton();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameConfigScreen(
          initialMode: mode,
          isTournament: isTournament,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TixoButton(
          label: 'SOLO PLAY',
          icon: Icons.person,
          onTap: () => _navigateTo(context, GameMode.solo, false),
        )
            .animate(delay: 200.ms)
            .fadeIn(duration: 300.ms)
            .slideX(begin: -0.2, end: 0),
        const SizedBox(height: 12),
        TixoButton(
          label: 'DUEL MODE',
          icon: Icons.people,
          style: TixoButtonStyle.secondary,
          onTap: () => _navigateTo(context, GameMode.duel, false),
        )
            .animate(delay: 300.ms)
            .fadeIn(duration: 300.ms)
            .slideX(begin: 0.2, end: 0),
        const SizedBox(height: 12),
        TixoButton(
          label: 'TOURNAMENT',
          icon: Icons.emoji_events,
          style: TixoButtonStyle.tertiary,
          onTap: () => _navigateTo(context, GameMode.solo, true),
        )
            .animate(delay: 400.ms)
            .fadeIn(duration: 300.ms)
            .slideX(begin: -0.2, end: 0),
        const SizedBox(height: 8),
        // How to play
        TextButton(
          onPressed: () {
            SoundService.instance.playButton();
            _showHowToPlay(context);
          },
          child: Text(
            'HOW TO PLAY',
            style: TextStyle(
              color: AppColors.textLight,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        )
            .animate(delay: 500.ms)
            .fadeIn(duration: 300.ms),
      ],
    );
  }

  void _showHowToPlay(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'HOW TO PLAY',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  color: AppColors.textMid,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _howToPlayItem('🎯', 'Tap an empty cell to place your mark'),
            _howToPlayItem('🏆', 'Get 3-in-a-row on 3×3, 4-in-a-row on 5×5, 5-in-a-row on 7×7'),
            _howToPlayItem('⏱️', 'With a timer set, move before time runs out or you lose'),
            _howToPlayItem('🏅', 'Tournament: play all rounds, most wins wins the championship'),
            _howToPlayItem('⚡', 'Tiebreaker: scores tied? A sudden-death round with reduced timer decides!'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _howToPlayItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
