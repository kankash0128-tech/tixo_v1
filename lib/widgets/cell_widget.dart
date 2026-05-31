import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../models/game_state.dart';

class CellWidget extends StatelessWidget {
  final int value;            // kEmpty, kPlayer1, kPlayer2
  final bool isWinningCell;
  final bool isLastPlaced;
  final VoidCallback? onTap;
  final double size;
  final int row;
  final int col;

  const CellWidget({
    super.key,
    required this.value,
    required this.isWinningCell,
    required this.row,
    required this.col,
    this.isLastPlaced = false,
    this.onTap,
    this.size = 48,
  });

  String get _semanticLabel {
    final pos = 'Row ${row + 1}, Column ${col + 1}';
    if (value == kPlayer1) return '$pos, X';
    if (value == kPlayer2) return '$pos, O';
    return '$pos, empty';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _semanticLabel,
      button: value == kEmpty,
      enabled: value == kEmpty && onTap != null,
      child: GestureDetector(
        onTap: value == kEmpty ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(size * 0.22),
            border: Border.all(
              color: _borderColor,
              width: isWinningCell ? 2.5 : 2,
            ),
            boxShadow: isWinningCell
                ? [
                    BoxShadow(
                      color: AppColors.winHighlight.withValues(alpha: 0.4),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Center(child: _buildSymbol()),
        ),
      ),
    );
  }

  Widget _buildSymbol() {
    if (value == kEmpty) return const SizedBox.shrink();

    final symbol   = value == kPlayer1 ? '✕' : '◯';
    final symColor = value == kPlayer1
        ? AppColors.playerX
        : AppColors.playerO;
    final fontSize = size * 0.5;

    Widget text = Text(
      symbol,
      style: TextStyle(
        color: symColor,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 1,
      ),
    );

    if (isLastPlaced) {
      return text
          .animate()
          .scale(
            begin: const Offset(0.3, 0.3),
            end: const Offset(1, 1),
            duration: 180.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 100.ms);
    }

    return text;
  }

  Color get _bgColor {
    if (isWinningCell) return AppColors.winBg;
    if (value == kPlayer1) return AppColors.playerXBg;
    if (value == kPlayer2) return AppColors.playerOBg;
    return AppColors.cellEmpty;
  }

  Color get _borderColor {
    if (isWinningCell) return AppColors.winHighlight;
    if (value == kPlayer1) return AppColors.playerXBorder;
    if (value == kPlayer2) return AppColors.playerOBorder;
    return AppColors.cellBorder;
  }
}
