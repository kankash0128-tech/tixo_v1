import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../providers/tournament_provider.dart';
import '../services/sound_service.dart';
import '../widgets/tixo_button.dart';
import 'game_screen.dart';
import 'tournament_results_screen.dart';

class GameOverScreen extends StatelessWidget {
  final GameResult result;
  final GameConfig config;
  final List<int> winningCells;
  final bool isTournamentRound;

  const GameOverScreen({
    super.key,
    required this.result,
    required this.config,
    required this.winningCells,
    this.isTournamentRound = false,
  });

  String get _headline {
    if (result.isDraw) return "IT'S A DRAW!";
    if (result.isTimeout) {
      final loser = result == GameResult.timeoutPlayer1 ? 'P1' : 'P2';
      return 'TIME\'S UP — $loser LOSES';
    }
    if (config.mode == GameMode.solo) {
      return result.winnerIndex == 1 ? 'YOU WIN! 🎉' : 'YOU LOSE 😤';
    }
    return result.winnerIndex == 1 ? 'P1 WINS! 🎉' : 'P2 WINS! 🎉';
  }

  Color get _headlineColor {
    if (result.isDraw) return AppColors.textMid;
    if (result.isTimeout) return AppColors.timerDanger;
    if (config.mode == GameMode.solo) {
      return result.winnerIndex == 1 ? AppColors.primary : AppColors.playerO;
    }
    return result.winnerIndex == 1 ? AppColors.playerX : AppColors.playerO;
  }

  @override
  Widget build(BuildContext context) {
    final tournament = context.read<TournamentProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Result headline ──
              _buildResultGraphic(),
              const SizedBox(height: 24),
              Text(
                _headline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _headlineColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.4, 0.4),
                    end: const Offset(1, 1),
                    curve: Curves.elasticOut,
                    duration: 600.ms,
                  )
                  .fadeIn(duration: 300.ms),
              const SizedBox(height: 40),

              // ── Buttons ──
              if (isTournamentRound) ...[
                _buildTournamentButtons(context, tournament),
              ] else ...[
                _buildStandaloneButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultGraphic() {
    if (result.isDraw) {
      return _AnimatedSymbolRow(symbols: ['✕', '◯'], colors: [AppColors.playerX, AppColors.playerO]);
    }
    if (result.winnerIndex == 1) {
      return _bigSymbol('✕', AppColors.playerX, AppColors.playerXBg);
    }
    return _bigSymbol('◯', AppColors.playerO, AppColors.playerOBg);
  }

  Widget _bigSymbol(String s, Color fg, Color bg) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: fg, width: 3),
        boxShadow: [
          BoxShadow(
            color: fg.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Text(
          s,
          style: TextStyle(
            color: fg,
            fontSize: 52,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          curve: Curves.elasticOut,
          duration: 700.ms,
        );
  }

  Widget _buildTournamentButtons(BuildContext context, TournamentProvider tp) {
    final t = tp.tournament!;

    if (t.isComplete) {
      return Column(
        children: [
          TixoButton(
            label: 'SEE RESULTS',
            icon: Icons.emoji_events,
            onTap: () {
              // Pop back to tournament screen, then show results
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => TournamentResultsScreen(state: t),
                ),
                (route) => route.isFirst,
              );
            },
          ),
        ],
      );
    } else {
      final isNextTiebreaker = t.isTiebreaker;
      return Column(
        children: [
          if (isNextTiebreaker)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '⚡ TIEBREAKER INCOMING ⚡',
                style: TextStyle(
                  color: AppColors.timerDanger,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .fadeIn(duration: 600.ms),
            ),
          TixoButton(
            label: isNextTiebreaker ? 'TIEBREAKER!' : 'NEXT ROUND',
            icon: Icons.arrow_forward_rounded,
            onTap: () {
              final nextConfig = tp.effectiveConfigForNextRound();
              context.read<GameProvider>().startGame(nextConfig);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const GameScreen(isTournamentRound: true),
                ),
              );
            },
          ),
        ],
      );
    }
  }

  Widget _buildStandaloneButtons(BuildContext context) {
    return Column(
      children: [
        TixoButton(
          label: 'PLAY AGAIN',
          icon: Icons.replay_rounded,
          onTap: () {
            SoundService.instance.playButton();
            context.read<GameProvider>().resetGame();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const GameScreen()),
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
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ],
    );
  }
}

class _AnimatedSymbolRow extends StatelessWidget {
  final List<String> symbols;
  final List<Color> colors;

  const _AnimatedSymbolRow({required this.symbols, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < symbols.length; i++) ...[
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: colors[i].withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors[i], width: 2.5),
            ),
            child: Center(
              child: Text(
                symbols[i],
                style: TextStyle(
                  color: colors[i],
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          )
              .animate(delay: Duration(milliseconds: i * 150))
              .scale(
                begin: const Offset(0.3, 0.3),
                end: const Offset(1, 1),
                curve: Curves.elasticOut,
                duration: 500.ms,
              ),
          if (i < symbols.length - 1) const SizedBox(width: 16),
        ],
      ],
    );
  }
}
