import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';

class TimerBarWidget extends StatelessWidget {
  final double progress; // 0.0 → 1.0
  final bool warning;
  final bool danger;
  final int remainingSeconds;

  const TimerBarWidget({
    super.key,
    required this.progress,
    this.warning = false,
    this.danger = false,
    required this.remainingSeconds,
  });

  Color get _barColor {
    if (danger)  return AppColors.timerDanger;
    if (warning) return AppColors.timerWarning;
    return AppColors.timerNormal;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Time remaining text
        Text(
          '0:${remainingSeconds.toString().padLeft(2, '0')}',
          style: TextStyle(
            color: _barColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        )
            .animate(target: danger ? 1 : 0)
            .shake(hz: 3, rotation: 0.01, duration: 500.ms),
        const SizedBox(height: 4),
        // Progress bar
        Container(
          height: 7,
          decoration: BoxDecoration(
            color: AppColors.cellEmpty,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 800),
              curve: Curves.linear,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: _barColor,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: danger
                      ? [
                          BoxShadow(
                            color: AppColors.timerDanger.withValues(alpha: 0.6),
                            blurRadius: 6,
                          )
                        ]
                      : [],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Circular timer ring (for splash / config preview) ───────────────────────

class TimerRingWidget extends StatelessWidget {
  final int seconds;
  final double size;

  const TimerRingWidget({
    super.key,
    required this.seconds,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.accent,
        border: Border.all(color: AppColors.primary, width: 3),
      ),
      child: Center(
        child: Text(
          '$seconds',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
