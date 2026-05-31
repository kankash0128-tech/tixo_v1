import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';

class ScoreWidget extends StatelessWidget {
  final int p1Score;
  final int p2Score;
  final int draws;
  final int currentPlayer;
  final GameMode mode;

  const ScoreWidget({
    super.key,
    required this.p1Score,
    required this.p2Score,
    this.draws = 0,
    required this.currentPlayer,
    required this.mode,
  });

  String get _p1Label => mode == GameMode.solo ? 'YOU' : 'P1';
  String get _p2Label => mode == GameMode.solo ? 'CPU' : 'P2';

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _playerScore(_p1Label, p1Score, AppColors.playerX, currentPlayer == 1),
        const SizedBox(width: 12),
        if (draws > 0)
          _drawScore(),
        const SizedBox(width: 12),
        _playerScore(_p2Label, p2Score, AppColors.playerO, currentPlayer == 2),
      ],
    );
  }

  Widget _playerScore(
    String label,
    int score,
    Color color,
    bool isActive,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? color.withValues(alpha: 0.15) : AppColors.cellEmpty,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? color : AppColors.cellBorder,
          width: isActive ? 2 : 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            '$score',
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textMid,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawScore() {
    return Column(
      children: [
        Text(
          '$draws',
          style: const TextStyle(
            color: AppColors.textLight,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'DRAW',
          style: TextStyle(
            color: AppColors.textLight,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
