import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/game_state.dart';
import 'cell_widget.dart';

class GameBoardWidget extends StatefulWidget {
  final GameState state;
  final void Function(int index) onCellTap;
  final double availableSize;

  const GameBoardWidget({
    super.key,
    required this.state,
    required this.onCellTap,
    required this.availableSize,
  });

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _lineController;
  late Animation<double> _lineProgress;
  List<int> _lastWinCells = [];

  @override
  void initState() {
    super.initState();
    _lineController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _lineProgress = CurvedAnimation(
      parent: _lineController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(GameBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newWinCells = widget.state.winningCells;
    if (newWinCells.isNotEmpty && _lastWinCells.isEmpty) {
      _lastWinCells = List<int>.from(newWinCells);
      _lineController.forward(from: 0);
    } else if (newWinCells.isEmpty) {
      _lastWinCells = [];
      _lineController.reset();
    }
  }

  @override
  void dispose() {
    _lineController.dispose();
    super.dispose();
  }

  Color _winnerColor() {
    final result = widget.state.result;
    if (result == GameResult.player1Wins) return AppColors.playerX;
    if (result == GameResult.player2Wins) return AppColors.playerO;
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.state.size;
    final gap = n <= 3 ? 6.0 : n <= 5 ? 5.0 : 4.0;
    final cellSize = (widget.availableSize - gap * (n + 1)) / n;

    final grid = Container(
      width: widget.availableSize,
      height: widget.availableSize,
      padding: EdgeInsets.all(gap),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: n,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
        ),
        itemCount: n * n,
        itemBuilder: (ctx, index) {
          final value = widget.state.board[index];
          final isWinning = widget.state.winningCells.contains(index);

          return CellWidget(
            value: value,
            isWinningCell: isWinning,
            row: index ~/ n,
            col: index % n,
            isLastPlaced: false,
            size: cellSize,
            onTap: widget.state.isOver ? null : () => widget.onCellTap(index),
          );
        },
      ),
    );

    return AnimatedBuilder(
      animation: _lineProgress,
      builder: (context, child) {
        return Stack(
          children: [
            child!,
            if (widget.state.winningCells.isNotEmpty)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _WinLinePainter(
                      winningCells: widget.state.winningCells,
                      n: n,
                      gap: gap,
                      cellSize: cellSize,
                      progress: _lineProgress.value,
                      color: _winnerColor(),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: grid,
    );
  }
}

class _WinLinePainter extends CustomPainter {
  final List<int> winningCells;
  final int n;
  final double gap;
  final double cellSize;
  final double progress;
  final Color color;

  const _WinLinePainter({
    required this.winningCells,
    required this.n,
    required this.gap,
    required this.cellSize,
    required this.progress,
    required this.color,
  });

  Offset _cellCenter(int index) {
    final row = index ~/ n;
    final col = index % n;
    final x = gap + col * (cellSize + gap) + cellSize / 2;
    final y = gap + row * (cellSize + gap) + cellSize / 2;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (winningCells.isEmpty || progress == 0) return;

    final start = _cellCenter(winningCells.first);
    final end   = _cellCenter(winningCells.last);
    final tip   = Offset.lerp(start, end, progress)!;

    // Outer glow shadow
    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = cellSize * 0.30
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawLine(start, tip, shadowPaint);

    // Main coloured line
    final mainPaint = Paint()
      ..color = color.withValues(alpha: 0.88)
      ..strokeWidth = cellSize * 0.18
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, tip, mainPaint);

    // White centre highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = cellSize * 0.06
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, tip, highlightPaint);

    // End-cap circle at tip as it draws
    if (progress < 1.0) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(tip, cellSize * 0.11, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_WinLinePainter old) =>
      old.progress != progress ||
      old.winningCells.length != winningCells.length ||
      old.color != color;
}
