import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../models/tournament_state.dart';

class TournamentTrackerWidget extends StatelessWidget {
  final TournamentState state;

  const TournamentTrackerWidget({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Round indicator
        Text(
          state.isTiebreaker
              ? '⚡ TIEBREAKER ⚡'
              : 'ROUND ${state.currentRound} OF ${state.totalRounds}',
          style: TextStyle(
            color: state.isTiebreaker
                ? AppColors.timerDanger
                : AppColors.textMid,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        )
            .animate(target: state.isTiebreaker ? 1 : 0)
            .shimmer(duration: 1200.ms, color: AppColors.accent),
        const SizedBox(height: 8),
        // Dot track
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < state.totalRounds; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _Dot(
                  index: i,
                  records: state.records,
                  isCurrentRound: i == state.records.length && !state.isComplete,
                ),
              ),
            // Extra dot for each tiebreaker
            if (state.tiebreakerCount > 0)
              for (int i = 0; i < state.tiebreakerCount; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _TiebreakerDot(
                    index: i,
                    records: state.records,
                    regularRounds: state.totalRounds,
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final int index;
  final List<RoundRecord> records;
  final bool isCurrentRound;

  const _Dot({
    required this.index,
    required this.records,
    required this.isCurrentRound,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    if (index < records.length) {
      final outcome = records[index].outcome;
      color = outcome == RoundOutcome.player1
          ? AppColors.dotWon
          : outcome == RoundOutcome.player2
              ? AppColors.dotLost
              : AppColors.dotDraw;
    } else {
      color = isCurrentRound ? AppColors.accent : AppColors.dotPending;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCurrentRound ? AppColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
    );
  }
}

class _TiebreakerDot extends StatelessWidget {
  final int index;
  final List<RoundRecord> records;
  final int regularRounds;

  const _TiebreakerDot({
    required this.index,
    required this.records,
    required this.regularRounds,
  });

  @override
  Widget build(BuildContext context) {
    final tbRecords = records.where((r) => r.wasTiebreaker).toList();
    Color color = AppColors.timerDanger.withValues(alpha: 0.3);
    if (index < tbRecords.length) {
      final outcome = tbRecords[index].outcome;
      color = outcome == RoundOutcome.player1
          ? AppColors.dotWon
          : outcome == RoundOutcome.player2
              ? AppColors.dotLost
              : AppColors.timerDanger.withValues(alpha: 0.5);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.timerDanger, width: 1.5),
      ),
    );
  }
}
