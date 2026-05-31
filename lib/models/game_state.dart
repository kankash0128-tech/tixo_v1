/// Represents the complete mutable state of a single game.
library;

import 'game_config.dart';

// ─── Cell Values ──────────────────────────────────────────────────────────────

const int kEmpty   = 0;
const int kPlayer1 = 1; // X — always human in solo, P1 in duel
const int kPlayer2 = 2; // O — AI in solo, P2 in duel

// ─── Game Result ─────────────────────────────────────────────────────────────

enum GameResult {
  ongoing,
  player1Wins,
  player2Wins,
  draw,
  timeoutPlayer1, // player 1 ran out of time
  timeoutPlayer2, // player 2 ran out of time
}

extension GameResultExt on GameResult {
  bool get isOver => this != GameResult.ongoing;

  /// Returns the numeric winner (1, 2, or 0 for draw/ongoing).
  int get winnerIndex {
    switch (this) {
      case GameResult.player1Wins:
      case GameResult.timeoutPlayer2: // P2 timed out → P1 wins
        return 1;
      case GameResult.player2Wins:
      case GameResult.timeoutPlayer1: // P1 timed out → P2 wins
        return 2;
      default:
        return 0;
    }
  }

  bool get isDraw => this == GameResult.draw;
  bool get isTimeout =>
      this == GameResult.timeoutPlayer1 || this == GameResult.timeoutPlayer2;
}

// ─── GameState ────────────────────────────────────────────────────────────────

class GameState {
  /// Flat list representing the board; index = row * size + col.
  final List<int> board;
  final int size;
  final int currentPlayer;    // 1 or 2
  final GameResult result;
  final List<int> winningCells; // indices of the winning line
  final int movesPlayed;
  final int remainingSeconds;  // ≤ 0 when no timer or not started

  const GameState({
    required this.board,
    required this.size,
    this.currentPlayer = kPlayer1,
    this.result = GameResult.ongoing,
    this.winningCells = const [],
    this.movesPlayed = 0,
    this.remainingSeconds = 0,
  });

  factory GameState.initial(GridSize gridSize, int timerSeconds) {
    final n = gridSize.size;
    return GameState(
      board: List.filled(n * n, kEmpty),
      size: n,
      currentPlayer: kPlayer1,
      result: GameResult.ongoing,
      winningCells: const [],
      movesPlayed: 0,
      remainingSeconds: timerSeconds,
    );
  }

  bool get isOver => result.isOver;

  bool isCellEmpty(int index) => board[index] == kEmpty;

  int cellAt(int row, int col) => board[row * size + col];

  List<int> get emptyCells => [
    for (int i = 0; i < board.length; i++)
      if (board[i] == kEmpty) i
  ];

  GameState copyWith({
    List<int>? board,
    int? currentPlayer,
    GameResult? result,
    List<int>? winningCells,
    int? movesPlayed,
    int? remainingSeconds,
  }) {
    return GameState(
      board: board ?? List.from(this.board),
      size: size,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      result: result ?? this.result,
      winningCells: winningCells ?? List.from(this.winningCells),
      movesPlayed: movesPlayed ?? this.movesPlayed,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }

  @override
  String toString() =>
      'GameState(player=$currentPlayer, result=$result, moves=$movesPlayed)';
}
