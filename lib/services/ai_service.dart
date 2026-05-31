/// Tixo AI — three difficulty levels.
///
/// Easy   → random valid move
/// Medium → greedy: take win > block threat > random
/// Hard   → Minimax + alpha-beta pruning (depth-limited for large boards)
library;

import 'dart:math';
import '../models/game_config.dart';
import '../models/game_state.dart';
import 'game_logic.dart';

class AiService {
  static final Random _rng = Random();

  // ─── Maximum search depth per grid size ──────────────────────────────────
  static int _maxDepth(int size) {
    if (size <= 3) return 9;   // full search for 3x3
    if (size <= 5) return 5;   // depth-limited for 5x5
    return 3;                  // aggressive limiting for 7x7
  }

  // ─── Public entry point ───────────────────────────────────────────────────

  /// Returns the best move index for [aiPlayer] given current [state].
  static int getBestMove(
    GameState state,
    Difficulty difficulty,
    int aiPlayer,
    int winLen,
  ) {
    final empties = state.emptyCells;
    if (empties.isEmpty) return -1;

    switch (difficulty) {
      case Difficulty.easy:
        return _randomMove(empties);
      case Difficulty.medium:
        return _greedyMove(state, aiPlayer, winLen, empties);
      case Difficulty.hard:
        return _minimaxMove(state, aiPlayer, winLen);
    }
  }

  // ─── Easy: random ────────────────────────────────────────────────────────

  static int _randomMove(List<int> empties) {
    return empties[_rng.nextInt(empties.length)];
  }

  // ─── Medium: greedy heuristic ────────────────────────────────────────────

  static int _greedyMove(
    GameState state,
    int aiPlayer,
    int winLen,
    List<int> empties,
  ) {
    final opp = aiPlayer == kPlayer1 ? kPlayer2 : kPlayer1;
    final size = state.size;
    final board = state.board;

    // 1. Can AI win immediately?
    for (final idx in empties) {
      final testBoard = List<int>.from(board)..[idx] = aiPlayer;
      if (GameLogic.checkWin(testBoard, size, winLen, aiPlayer).isNotEmpty) {
        return idx;
      }
    }

    // 2. Must block opponent win?
    for (final idx in empties) {
      final testBoard = List<int>.from(board)..[idx] = opp;
      if (GameLogic.checkWin(testBoard, size, winLen, opp).isNotEmpty) {
        return idx;
      }
    }

    // 3. Try to create a fork (two threats at once) — medium effort
    for (final idx in empties) {
      final testBoard = List<int>.from(board)..[idx] = aiPlayer;
      int threats = _countThreats(testBoard, size, winLen, aiPlayer);
      if (threats >= 2) return idx;
    }

    // 4. Prefer centre, then near-centre, then random
    final centre = (size ~/ 2) * size + (size ~/ 2);
    if (board[centre] == kEmpty) return centre;

    // Near-centre cells
    final nearCentre = <int>[];
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        final r = size ~/ 2 + dr;
        final c = size ~/ 2 + dc;
        final i = r * size + c;
        if (r >= 0 && r < size && c >= 0 && c < size && board[i] == kEmpty) {
          nearCentre.add(i);
        }
      }
    }
    if (nearCentre.isNotEmpty) {
      return nearCentre[_rng.nextInt(nearCentre.length)];
    }

    return _randomMove(empties);
  }

  static int _countThreats(List<int> board, int size, int winLen, int player) {
    int count = 0;
    for (int i = 0; i < board.length; i++) {
      if (board[i] != kEmpty) continue;
      final test = List<int>.from(board)..[i] = player;
      if (GameLogic.checkWin(test, size, winLen, player).isNotEmpty) count++;
    }
    return count;
  }

  // ─── Hard: Minimax + alpha-beta ───────────────────────────────────────────

  static int _minimaxMove(GameState state, int aiPlayer, int winLen) {
    final size  = state.size;
    final board = List<int>.from(state.board);
    final opp   = aiPlayer == kPlayer1 ? kPlayer2 : kPlayer1;
    final depth = _maxDepth(size);

    int bestScore = -999999;
    int bestMove  = -1;

    final candidates = GameLogic.candidateMoves(board, size);

    // Move ordering: prefer centre and near-centre
    candidates.sort((a, b) {
      final ar = a ~/ size, ac = a % size;
      final br = b ~/ size, bc = b % size;
      final ad = (ar - size ~/ 2).abs() + (ac - size ~/ 2).abs();
      final bd = (br - size ~/ 2).abs() + (bc - size ~/ 2).abs();
      return ad.compareTo(bd);
    });

    for (final move in candidates) {
      board[move] = aiPlayer;
      final score = _minimax(
        board, size, winLen, depth - 1, -999999, 999999, false, aiPlayer, opp,
      );
      board[move] = kEmpty;

      if (score > bestScore) {
        bestScore = score;
        bestMove  = move;
      }
    }

    // Fallback to random if minimax returned nothing (shouldn't happen)
    if (bestMove == -1) {
      final empties = state.emptyCells;
      bestMove = empties[_rng.nextInt(empties.length)];
    }

    return bestMove;
  }

  static int _minimax(
    List<int> board,
    int size,
    int winLen,
    int depth,
    int alpha,
    int beta,
    bool isMaximising,
    int aiPlayer,
    int opp,
  ) {
    // Check terminal states
    final lastPlayer = isMaximising ? opp : aiPlayer; // who just moved
    final win = GameLogic.checkWin(board, size, winLen, lastPlayer);
    if (win.isNotEmpty) {
      final score = lastPlayer == aiPlayer ? 100000 + depth : -(100000 + depth);
      return score;
    }
    if (GameLogic.isBoardFull(board)) return 0;
    if (depth == 0) {
      return GameLogic.heuristic(board, size, winLen, aiPlayer);
    }

    final candidates = GameLogic.candidateMoves(board, size);

    if (isMaximising) {
      int maxScore = -999999;
      for (final move in candidates) {
        board[move] = aiPlayer;
        final score = _minimax(
          board, size, winLen, depth - 1, alpha, beta, false, aiPlayer, opp,
        );
        board[move] = kEmpty;
        maxScore = max(maxScore, score);
        alpha    = max(alpha, score);
        if (beta <= alpha) break; // β-cutoff
      }
      return maxScore;
    } else {
      int minScore = 999999;
      for (final move in candidates) {
        board[move] = opp;
        final score = _minimax(
          board, size, winLen, depth - 1, alpha, beta, true, aiPlayer, opp,
        );
        board[move] = kEmpty;
        minScore = min(minScore, score);
        beta     = min(beta, score);
        if (beta <= alpha) break; // α-cutoff
      }
      return minScore;
    }
  }
}
