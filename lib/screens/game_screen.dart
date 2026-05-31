import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../providers/tournament_provider.dart';
import '../widgets/game_board_widget.dart';
import '../widgets/timer_bar_widget.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  /// When true, this game is part of a tournament (managed by TournamentProvider).
  final bool isTournamentRound;

  const GameScreen({super.key, this.isTournamentRound = false});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _resultHandled = false;

  // Game-over celebration state
  bool _gameOverPending = false;
  int _countdown = 10;
  Timer? _countdownTimer;

  // Captured values when game ends
  GameResult? _pendingResult;
  GameConfig? _pendingConfig;
  List<int> _pendingWinCells = [];

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ── Called once when game ends ────────────────────────────────────────────
  void _startGameOverCountdown(
    GameResult result,
    GameConfig config,
    List<int> winCells,
  ) {
    _pendingResult   = result;
    _pendingConfig   = config;
    _pendingWinCells = winCells;

    setState(() {
      _gameOverPending = true;
      _countdown = 10;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _countdown--);
      if (_countdown <= 0) {
        timer.cancel();
        _navigateAway();
      }
    });
  }

  void _navigateAway() {
    _countdownTimer?.cancel();
    if (!mounted) return;
    _onGameOver(
      context,
      _pendingResult!,
      _pendingConfig!,
      _pendingWinCells,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        // Handle game over — guarded so we fire exactly once
        if (game.state.isOver && !_resultHandled) {
          _resultHandled = true;
          final capturedResult   = game.state.result;
          final capturedConfig   = game.config;
          final capturedWinCells = List<int>.from(game.state.winningCells);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _startGameOverCountdown(capturedResult, capturedConfig, capturedWinCells);
          });
        }

        final config = game.config;
        final state  = game.state;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (_gameOverPending) {
              _navigateAway();
              return;
            }
            final shouldPop = await _confirmExit(context);
            if (shouldPop && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  final availableWidth  = constraints.maxWidth - 32;
                  final availableHeight = constraints.maxHeight;
                  final boardSize = (availableWidth < availableHeight * 0.7
                      ? availableWidth
                      : availableHeight * 0.65).toDouble();

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // ── Top bar ──
                        _TopBar(config: config, state: state),
                        const SizedBox(height: 12),

                        // ── Timer bar ──
                        if (config.effectiveTimerSeconds > 0) ...[
                          TimerBarWidget(
                            progress: game.timerProgress,
                            warning: game.timerWarning,
                            danger: game.timerDanger,
                            remainingSeconds: game.remainingSeconds,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // ── Turn indicator / Win banner ──
                        if (_gameOverPending)
                          _WinBanner(state: state, config: config)
                        else
                          _TurnIndicator(
                            state: state,
                            config: config,
                            aiThinking: game.aiThinking,
                          ),
                        const SizedBox(height: 16),

                        // ── Game board ──
                        Center(
                          child: GameBoardWidget(
                            state: state,
                            onCellTap: game.makeMove,
                            availableSize: boardSize,
                          ),
                        ),
                        const Spacer(),

                        // ── Countdown banner (only after game over) ──
                        if (_gameOverPending)
                          _CountdownBanner(
                            countdown: _countdown,
                            onTap: _navigateAway,
                          ),
                        if (_gameOverPending) const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _onGameOver(
    BuildContext context,
    GameResult result,
    GameConfig config,
    List<int> winningCells,
  ) {
    final isTournament = widget.isTournamentRound;
    if (isTournament) {
      context.read<TournamentProvider>().recordRound(result);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => GameOverScreen(
            result: result,
            config: config,
            winningCells: winningCells,
            isTournamentRound: true,
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GameOverScreen(
            result: result,
            config: config,
            winningCells: winningCells,
            isTournamentRound: false,
          ),
        ),
      );
    }
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Quit Game?',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Progress will be lost.',
          style: TextStyle(color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'KEEP PLAYING',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'QUIT',
              style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

// ─── Win banner (replaces turn indicator after game ends) ────────────────────

class _WinBanner extends StatelessWidget {
  final GameState state;
  final GameConfig config;

  const _WinBanner({required this.state, required this.config});

  String get _text {
    switch (state.result) {
      case GameResult.player1Wins:
        return config.mode == GameMode.solo ? '🎉 YOU WIN!' : '🎉 PLAYER 1 WINS!';
      case GameResult.player2Wins:
        return config.mode == GameMode.solo ? '🤖 CPU WINS' : '🎉 PLAYER 2 WINS!';
      case GameResult.draw:
        return "🤝 IT'S A DRAW!";
      case GameResult.timeoutPlayer1:
        return config.mode == GameMode.solo ? '⏰ TIME\'S UP!' : '⏰ PLAYER 1 TIMED OUT';
      case GameResult.timeoutPlayer2:
        return config.mode == GameMode.solo ? '⏰ CPU TIMED OUT' : '⏰ PLAYER 2 TIMED OUT';
      case GameResult.ongoing:
        return '';
    }
  }

  Color get _color {
    switch (state.result) {
      case GameResult.player1Wins:
      case GameResult.timeoutPlayer2:
        return AppColors.playerX;
      case GameResult.player2Wins:
      case GameResult.timeoutPlayer1:
        return AppColors.playerO;
      default:
        return AppColors.textMid;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _text,
      style: TextStyle(
        color: _color,
        fontSize: 18,
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
      ),
    )
        .animate()
        .scale(begin: const Offset(0.7, 0.7), duration: 400.ms, curve: Curves.elasticOut)
        .fadeIn(duration: 300.ms);
  }
}

// ─── Countdown banner ─────────────────────────────────────────────────────────

class _CountdownBanner extends StatelessWidget {
  final int countdown;
  final VoidCallback onTap;

  const _CountdownBanner({required this.countdown, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cellBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated countdown circle
            SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: countdown / 10.0,
                    strokeWidth: 3,
                    backgroundColor: AppColors.cellBorder,
                    color: AppColors.primary,
                  ),
                  Text(
                    '$countdown',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Moving on…',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Tap to continue now',
                  style: TextStyle(
                    color: AppColors.textMid,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMid),
          ],
        ),
      ),
    ).animate().slideY(begin: 0.3, duration: 400.ms, curve: Curves.easeOut).fadeIn(duration: 300.ms);
  }
}

// ─── Top bar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final GameConfig config;
  final GameState state;

  const _TopBar({required this.config, required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cellEmpty,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.close,
              size: 20,
              color: AppColors.textDark,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            config.isTournament
                ? 'TOURNAMENT'
                : config.mode == GameMode.solo
                    ? 'SOLO PLAY'
                    : 'DUEL MODE',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.cellEmpty,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cellBorder),
          ),
          child: Text(
            config.gridSize.label,
            style: TextStyle(
              color: AppColors.textMid,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Turn indicator ───────────────────────────────────────────────────────────

class _TurnIndicator extends StatelessWidget {
  final GameState state;
  final GameConfig config;
  final bool aiThinking;

  const _TurnIndicator({
    required this.state,
    required this.config,
    required this.aiThinking,
  });

  String get _text {
    if (aiThinking) return 'CPU IS THINKING…';
    if (state.isOver) return '';
    if (config.mode == GameMode.solo) {
      return state.currentPlayer == kPlayer1 ? 'YOUR TURN' : 'CPU\'S TURN';
    }
    return state.currentPlayer == kPlayer1 ? 'PLAYER 1\'s TURN' : 'PLAYER 2\'s TURN';
  }

  Color get _color {
    if (aiThinking) return AppColors.playerO;
    return state.currentPlayer == kPlayer1
        ? AppColors.playerX
        : AppColors.playerO;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: state.isOver
          ? const SizedBox(height: 20)
          : Row(
              key: ValueKey(_text),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fadeIn(duration: 500.ms),
                const SizedBox(width: 8),
                Text(
                  _text,
                  style: TextStyle(
                    color: _color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
    );
  }
}
