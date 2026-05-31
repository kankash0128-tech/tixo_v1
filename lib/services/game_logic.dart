/// Core game logic: win detection, draw detection, board evaluation.
/// Supports 3x3 (win=3), 5x5 (win=4), 7x7 (win=5).
library;

import '../models/game_state.dart';

class GameLogic {
  // ─── Public API ───────────────────────────────────────────────────────────

  /// Checks if [player] has won on [board] of [size] requiring [winLen] in a row.
  /// Returns the winning cell indices, or empty list if no win.
  static List<int> checkWin(List<int> board, int size, int winLen, int player) {
    // Rows
    for (int r = 0; r < size; r++) {
      final line = _checkLine(board, size, player, winLen, r, 0, 0, 1);
      if (line.isNotEmpty) return line;
    }
    // Columns
    for (int c = 0; c < size; c++) {
      final line = _checkLine(board, size, player, winLen, 0, c, 1, 0);
      if (line.isNotEmpty) return line;
    }
    // Diagonals (top-left → bottom-right)
    for (int r = 0; r <= size - winLen; r++) {
      for (int c = 0; c <= size - winLen; c++) {
        final line = _checkLine(board, size, player, winLen, r, c, 1, 1);
        if (line.isNotEmpty) return line;
      }
    }
    // Anti-diagonals (top-right → bottom-left)
    for (int r = 0; r <= size - winLen; r++) {
      for (int c = winLen - 1; c < size; c++) {
        final line = _checkLine(board, size, player, winLen, r, c, 1, -1);
        if (line.isNotEmpty) return line;
      }
    }
    return [];
  }

  /// Returns true when no empty cells remain.
  static bool isBoardFull(List<int> board) => !board.contains(kEmpty);

  /// Evaluates the game result after a move.
  static GameResult evaluateResult(
    List<int> board,
    int size,
    int winLen,
    int lastPlayer,
  ) {
    final win = checkWin(board, size, winLen, lastPlayer);
    if (win.isNotEmpty) {
      return lastPlayer == kPlayer1
          ? GameResult.player1Wins
          : GameResult.player2Wins;
    }
    if (isBoardFull(board)) return GameResult.draw;
    return GameResult.ongoing;
  }

  // ─── Heuristic score for AI ───────────────────────────────────────────────

  /// Returns a heuristic score of the board from [aiPlayer]'s perspective.
  /// Used by the AI for depth-limited search on larger boards.
  static int heuristic(List<int> board, int size, int winLen, int aiPlayer) {
    int score = 0;
    final opp = aiPlayer == kPlayer1 ? kPlayer2 : kPlayer1;

    // Score all possible winning lines
    final lines = _allLines(size, winLen);
    for (final line in lines) {
      int aiCount  = 0;
      int oppCount = 0;
      for (final idx in line) {
        if (board[idx] == aiPlayer) aiCount++;
        else if (board[idx] == opp) oppCount++;
      }
      if (oppCount == 0 && aiCount > 0) {
        score += _lineScore(aiCount, winLen);
      } else if (aiCount == 0 && oppCount > 0) {
        score -= _lineScore(oppCount, winLen) * 2; // Prioritise blocking
      }
    }

    // Bonus for centre control
    final centre = (size ~/ 2) * size + (size ~/ 2);
    if (board[centre] == aiPlayer) score += 10;
    else if (board[centre] == opp) score -= 10;

    return score;
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  /// Checks a line starting at (r, c) going (dr, dc).
  static List<int> _checkLine(
    List<int> board,
    int size,
    int player,
    int winLen,
    int r,
    int c,
    int dr,
    int dc,
  ) {
    final indices = <int>[];
    int cr = r, cc = c;
    for (int i = 0; i < winLen; i++) {
      if (cr < 0 || cr >= size || cc < 0 || cc >= size) return [];
      final idx = cr * size + cc;
      if (board[idx] != player) return [];
      indices.add(idx);
      cr += dr;
      cc += dc;
    }
    return indices;
  }

  static int _lineScore(int count, int winLen) {
    if (count == winLen)     return 100000;
    if (count == winLen - 1) return 1000;
    if (count == winLen - 2) return 100;
    return 10;
  }

  /// Generates all possible winning-line index lists for a board.
  static List<List<int>> _allLines(int size, int winLen) {
    final lines = <List<int>>[];
    // Rows
    for (int r = 0; r < size; r++) {
      for (int c = 0; c <= size - winLen; c++) {
        lines.add([for (int k = 0; k < winLen; k++) r * size + c + k]);
      }
    }
    // Columns
    for (int c = 0; c < size; c++) {
      for (int r = 0; r <= size - winLen; r++) {
        lines.add([for (int k = 0; k < winLen; k++) (r + k) * size + c]);
      }
    }
    // Diagonals (↘)
    for (int r = 0; r <= size - winLen; r++) {
      for (int c = 0; c <= size - winLen; c++) {
        lines.add([for (int k = 0; k < winLen; k++) (r + k) * size + c + k]);
      }
    }
    // Anti-diagonals (↙)
    for (int r = 0; r <= size - winLen; r++) {
      for (int c = winLen - 1; c < size; c++) {
        lines.add([for (int k = 0; k < winLen; k++) (r + k) * size + c - k]);
      }
    }
    return lines;
  }

  /// Gets moves near existing pieces (within [radius] cells).
  /// Falls back to all empty cells if none found.
  static List<int> candidateMoves(List<int> board, int size, {int radius = 2}) {
    final occupied = <int>{};
    for (int i = 0; i < board.length; i++) {
      if (board[i] != kEmpty) occupied.add(i);
    }
    if (occupied.isEmpty) {
      // Return centre cell for first move
      final centre = (size ~/ 2) * size + (size ~/ 2);
      return [centre];
    }

    final candidates = <int>{};
    for (final pos in occupied) {
      final r = pos ~/ size;
      final c = pos % size;
      for (int dr = -radius; dr <= radius; dr++) {
        for (int dc = -radius; dc <= radius; dc++) {
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
            final ni = nr * size + nc;
            if (board[ni] == kEmpty) candidates.add(ni);
          }
        }
      }
    }
    return candidates.isEmpty
        ? board.asMap().keys.where((i) => board[i] == kEmpty).toList()
        : candidates.toList();
  }
}
