import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/game_provider.dart';
import '../providers/tournament_provider.dart';
import '../widgets/score_widget.dart';
import '../widgets/tixo_button.dart';
import '../widgets/tournament_tracker_widget.dart';
import 'game_screen.dart';
import 'tournament_results_screen.dart';

/// The inter-round lobby shown between tournament games.
class TournamentScreen extends StatelessWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TournamentProvider>(
      builder: (ctx, tp, _) {
        final t = tp.tournament;
        if (t == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (t.isComplete) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TournamentResultsScreen(state: t),
              ),
            );
          });
          return const SizedBox.shrink();
        }

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  // ── Header ──
                  Text(
                    'TOURNAMENT',
                    style: TextStyle(
                      color: AppColors.textMid,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Score ──
                  ScoreWidget(
                    p1Score: t.player1Wins,
                    p2Score: t.player2Wins,
                    draws: t.draws,
                    currentPlayer: 1,
                    mode: t.config.mode,
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 24),

                  // ── Round tracker ──
                  TournamentTrackerWidget(state: t)
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 300.ms),

                  const SizedBox(height: 40),

                  // ── Tiebreaker notice ──
                  if (t.isTiebreaker) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.timerDanger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.timerDanger,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '⚡ TIEBREAKER ⚡',
                            style: TextStyle(
                              color: AppColors.timerDanger,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .shimmer(duration: 1000.ms, color: AppColors.accent),
                          const SizedBox(height: 6),
                          Text(
                            'Scores are tied! This round decides the champion.\n'
                            'Timer: ${tp.tournament!.tiebreakerTimer.label}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  const Spacer(),

                  TixoButton(
                    label: t.isTiebreaker
                        ? '⚡ PLAY TIEBREAKER'
                        : 'PLAY ROUND ${t.currentRound}',
                    icon: Icons.play_arrow_rounded,
                    onTap: () {
                      final config = tp.effectiveConfigForNextRound();
                      context.read<GameProvider>().startGame(config);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GameScreen(isTournamentRound: true),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TixoButton(
                    label: 'QUIT TOURNAMENT',
                    style: TixoButtonStyle.tertiary,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: Text(
                            'Quit Tournament?',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          content: Text(
                            'All tournament progress will be lost.',
                            style: TextStyle(color: AppColors.textDark),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                'KEEP PLAYING',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                tp.reset();
                                Navigator.of(context)
                                    .popUntil((route) => route.isFirst);
                              },
                              child: Text(
                                'QUIT',
                                style: TextStyle(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
