/// GameProvider — manages a single game session's state.
/// Handles: moves, timer, AI turns, win/draw detection.
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../services/ai_service.dart';
import '../services/game_logic.dart';
import '../services/sound_service.dart';

class GameProvider extends ChangeNotifier {
  // ─── Configuration ──────────────────────────────────────────────────────
  late GameConfig _config;
  GameConfig get config => _config;

  // ─── State ───────────────────────────────────────────────────────────────
  late GameState _state;
  GameState get state => _state;

  bool _aiThinking = false;
  bool get aiThinking => _aiThinking;

  // ─── Timer ───────────────────────────────────────────────────────────────
  Timer? _timer;
  int _remainingSeconds = 0;
  int get remainingSeconds => _remainingSeconds;

  bool get timerEnabled => _config.effectiveTimerSeconds > 0;
  int get maxTimerSeconds => _config.effectiveTimerSeconds;

  double get timerProgress {
    if (!timerEnabled || maxTimerSeconds == 0) return 1.0;
    return _remainingSeconds / maxTimerSeconds;
  }

  bool get timerWarning  => timerProgress <= 0.4 && timerEnabled;
  bool get timerDanger   => timerProgress <= 0.2 && timerEnabled;

  // ─── Lifecycle ────────────────────────────────────────────────────────────

  void startGame(GameConfig config) {
    _config = config;
    final timer  = config.effectiveTimerSeconds;
    _state = GameState.initial(config.gridSize, timer);
    _remainingSeconds = timer;
    _cancelTimer();
    notifyListeners();

    // If solo mode and somehow AI goes first (P2 = AI, P1 always goes first)
    // P1 is always human; AI is P2 — so no AI move needed at start.
    if (timerEnabled) _startTimer();
  }

  void resetGame() => startGame(_config);

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }

  // ─── Player Move ──────────────────────────────────────────────────────────

  /// Called when a human player taps cell [index].
  void makeMove(int index) {
    if (_state.isOver) return;
    if (!_state.isCellEmpty(index)) return;
    if (_aiThinking) return;

    // In solo mode, only P1 (human) can tap
    if (_config.mode == GameMode.solo && _state.currentPlayer == kPlayer2) {
      return;
    }

    _applyMove(index, _state.currentPlayer);
  }

  // ─── Internal Move Application ─────────────────────────────────────────

  void _applyMove(int index, int player) {
    _cancelTimer();
    HapticFeedback.lightImpact();

    final newBoard = List<int>.from(_state.board)..[index] = player;
    final winLen   = _config.gridSize.winLength;
    final size     = _state.size;
    final winCells = GameLogic.checkWin(newBoard, size, winLen, player);

    final sound = SoundService.instance;

    GameResult result;
    if (winCells.isNotEmpty) {
      result = player == kPlayer1
          ? GameResult.player1Wins
          : GameResult.player2Wins;
      HapticFeedback.heavyImpact();
      // Solo mode: differentiate win (human) vs lose (CPU wins)
      if (_config.mode == GameMode.solo) {
        if (player == kPlayer1) {
          sound.playWin();
        } else {
          sound.playLose();
        }
      } else {
        sound.playWin();
      }
    } else if (GameLogic.isBoardFull(newBoard)) {
      result = GameResult.draw;
      HapticFeedback.mediumImpact();
      sound.playDraw();
    } else {
      result = GameResult.ongoing;
      sound.playTap();
    }

    final nextPlayer = player == kPlayer1 ? kPlayer2 : kPlayer1;
    _state = _state.copyWith(
      board: newBoard,
      currentPlayer: result.isOver ? player : nextPlayer,
      result: result,
      winningCells: winCells,
      movesPlayed: _state.movesPlayed + 1,
      remainingSeconds: _config.effectiveTimerSeconds,
    );
    _remainingSeconds = _config.effectiveTimerSeconds;
    notifyListeners();

    if (!_state.isOver) {
      if (_config.mode == GameMode.solo && nextPlayer == kPlayer2) {
        _scheduleAiMove();
      } else if (timerEnabled) {
        _startTimer();
      }
    }
  }

  // ─── AI Move ─────────────────────────────────────────────────────────────

  void _scheduleAiMove() {
    _aiThinking = true;
    notifyListeners();

    // Brief artificial delay so the AI doesn't feel instantaneous
    final delay = _aiDelay(_config.difficulty, _config.gridSize);
    Future.delayed(delay, _executeAiMove);
  }

  void _executeAiMove() {
    if (_state.isOver) {
      _aiThinking = false;
      notifyListeners();
      return;
    }
    final move = AiService.getBestMove(
      _state,
      _config.difficulty,
      kPlayer2,
      _config.gridSize.winLength,
    );
    _aiThinking = false;
    if (move >= 0) {
      // _applyMove will internally call _startTimer() for P1's next turn
      _applyMove(move, kPlayer2);
    } else {
      // No moves available — board must be full — force draw evaluation
      _state = _state.copyWith(result: GameResult.draw);
      notifyListeners();
    }
  }

  Duration _aiDelay(Difficulty d, GridSize g) {
    // Harder AI + bigger board = more "thinking" delay for UX
    switch (d) {
      case Difficulty.easy:   return const Duration(milliseconds: 400);
      case Difficulty.medium: return const Duration(milliseconds: 600);
      case Difficulty.hard:
        if (g == GridSize.large) return const Duration(milliseconds: 1200);
        if (g == GridSize.medium) return const Duration(milliseconds: 900);
        return const Duration(milliseconds: 700);
    }
  }

  // ─── Timer ────────────────────────────────────────────────────────────────

  void _startTimer() {
    if (!timerEnabled) return;
    _cancelTimer();
    _remainingSeconds = _config.effectiveTimerSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer t) {
    if (_state.isOver) {
      _cancelTimer();
      return;
    }
    if (_remainingSeconds <= 0) {
      // Already at zero — safety guard
      _cancelTimer();
      _handleTimeout();
    } else {
      _remainingSeconds--;
      notifyListeners();
      // Play appropriate timer sound
      if (_remainingSeconds <= 3 && _remainingSeconds > 0) {
        SoundService.instance.playTimerDanger();
      } else if (_remainingSeconds > 0) {
        SoundService.instance.playTimerTick();
      }
      if (_remainingSeconds == 0) {
        _cancelTimer();
        _handleTimeout();
      }
    }
  }

  void _handleTimeout() {
    HapticFeedback.heavyImpact();
    // The player whose turn it is loses
    final loser = _state.currentPlayer;
    final result = loser == kPlayer1
        ? GameResult.timeoutPlayer1
        : GameResult.timeoutPlayer2;

    _state = _state.copyWith(result: result, remainingSeconds: 0);
    _remainingSeconds = 0;
    SoundService.instance.playLose(); // timeout = loss for the timed-out player
    notifyListeners();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }
}
