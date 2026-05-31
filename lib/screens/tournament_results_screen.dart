import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';
import '../models/tournament_state.dart';
import '../providers/tournament_provider.dart';
import '../services/sound_service.dart';
import '../widgets/tixo_button.dart';
import 'game_config_screen.dart';

class TournamentResultsScreen extends StatelessWidget {
  final TournamentState state;

  const TournamentResultsScreen({super.key, required this.state});

  String get _winnerLabel {
    final w = state.overallWinner;
    if (w == null) return 'TOURNAMENT DRAW';
    if (state.config.mode == GameMode.solo) {
      return w == 1 ? 'YOU WIN THE TOURNAMENT! 🏆' : 'CPU WINS THE TOURNAMENT';
    }
    return 'PLAYER $w WINS THE TOURNAMENT! 🏆';
  }

  Color get _winnerColor {
    final w = state.overallWinner;
    if (w == null) return AppColors.textMid;
    return w == 1 ? AppColors.playerX : AppColors.playerO;
  }

  @override
  Widget build(BuildContext context) {
    // Play sound once when the screen appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.overallWinner != null) {
        SoundService.instance.playTournamentWin();
      } else {
        SoundService.instance.playDraw();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // ── Trophy ──
              _Trophy(winner: state.overallWinner),
              const SizedBox(height: 24),

              // ── Winner headline ──
              Text(
                _winnerLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _winnerColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1, 1),
                    curve: Curves.elasticOut,
                    duration: 700.ms,
                    delay: 200.ms,
                  )
                  .fadeIn(duration: 300.ms),

              const SizedBox(height: 32),

              // ── Score breakdown ──
              _ScoreBreakdown(state: state),
              const SizedBox(height: 24),

              // ── Round history ──
              _RoundHistory(state: state),

              const Spacer(),

              // ── Actions ──
              TixoButton(
                label: 'PLAY AGAIN',
                icon: Icons.replay_rounded,
                onTap: () {
                  SoundService.instance.playButton();
                  context.read<TournamentProvider>().reset();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => GameConfigScreen(
                        initialMode: state.config.mode,
                        isTournament: true,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              TixoButton(
                label: 'HOME',
                icon: Icons.home_rounded,
                style: TixoButtonStyle.tertiary,
                onTap: () {
                  SoundService.instance.playButton();
                  context.read<TournamentProvider>().reset();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trophy extends StatelessWidget {
  final int? winner;
  const _Trophy({required this.winner});

  @override
  Widget build(BuildContext context) {
    final color = winner == null
        ? AppColors.textMid
        : winner == 1
            ? AppColors.playerX
            : AppColors.playerO;

    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Text(
          winner != null ? '🏆' : '🤝',
          style: const TextStyle(fontSize: 52),
        ),
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          curve: Curves.elasticOut,
          duration: 800.ms,
        );
  }
}

class _ScoreBreakdown extends StatelessWidget {
  final TournamentState state;
  const _ScoreBreakdown({required this.state});

  @override
  Widget build(BuildContext context) {
    final p1Label = state.config.mode == GameMode.solo ? 'YOU' : 'P1';
    final p2Label = state.config.mode == GameMode.solo ? 'CPU' : 'P2';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _scoreColumn(p1Label, state.player1Wins, AppColors.playerX),
          _drawColumn(state.draws),
          _scoreColumn(p2Label, state.player2Wins, AppColors.playerO),
        ],
      ),
    )
        .animate(delay: 400.ms)
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, end: 0);
  }

  Widget _scoreColumn(String label, int score, Color color) {
    return Column(
      children: [
        Text(
          '$score',
          style: TextStyle(
            color: color,
            fontSize: 40,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMid,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _drawColumn(int draws) {
    if (draws == 0) return const SizedBox.shrink();
    return Column(
      children: [
        Text(
          '$draws',
          style: TextStyle(
            color: AppColors.textLight,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          'DRAW',
          style: TextStyle(
            color: AppColors.textLight,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _RoundHistory extends StatelessWidget {
  final TournamentState state;
  const _RoundHistory({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.records.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ROUND HISTORY',
          style: TextStyle(
            color: AppColors.textMid,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: state.records.asMap().entries.map((entry) {
            final i = entry.key;
            final record = entry.value;

            Color color;
            String icon;
            switch (record.outcome) {
              case RoundOutcome.player1:
                color = AppColors.playerX;
                icon  = '✕';
              case RoundOutcome.player2:
                color = AppColors.playerO;
                icon  = '◯';
              case RoundOutcome.draw:
                color = AppColors.textMid;
                icon  = '=';
              case RoundOutcome.pending:
                color = AppColors.cellBorder;
                icon  = '?';
            }

            return Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color, width: 2),
              ),
              child: Center(
                child: Text(
                  icon,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            )
                .animate(delay: Duration(milliseconds: 500 + i * 80))
                .scale(
                  begin: const Offset(0.3, 0.3),
                  end: const Offset(1, 1),
                  curve: Curves.elasticOut,
                  duration: 400.ms,
                );
          }).toList(),
        ),
        if (state.tiebreakerCount > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.bolt, color: AppColors.timerDanger, size: 14),
              const SizedBox(width: 4),
              Text(
                '${state.tiebreakerCount} tiebreaker${state.tiebreakerCount > 1 ? 's' : ''} played',
                style: TextStyle(
                  color: AppColors.timerDanger,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
