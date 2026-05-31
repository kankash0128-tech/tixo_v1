/// All configurable parameters for a Tixo game session.
library;

// ─── Enumerations ─────────────────────────────────────────────────────────────

enum GridSize {
  small(3, 3),
  medium(5, 4),
  large(7, 5);

  const GridSize(this.size, this.winLength);

  /// Number of rows/columns.
  final int size;

  /// How many in a row are needed to win.
  final int winLength;

  String get label {
    return '${size}x$size';
  }
}

enum Difficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case Difficulty.easy:   return 'EASY';
      case Difficulty.medium: return 'MEDIUM';
      case Difficulty.hard:   return 'HARD';
    }
  }

  String get description {
    switch (this) {
      case Difficulty.easy:   return 'Random moves';
      case Difficulty.medium: return 'Blocks & attacks';
      case Difficulty.hard:   return 'Unbeatable AI';
    }
  }
}

enum TimerOption {
  off(0),
  ten(10),
  fifteen(15),
  twenty(20);

  const TimerOption(this.seconds);

  /// 0 means no timer.
  final int seconds;

  bool get isEnabled => seconds > 0;

  String get label {
    if (seconds == 0) return 'NO LIMIT';
    return '${seconds}s';
  }
}

enum GameMode {
  solo,   // 1 player vs AI
  duel;   // 2 players on same device

  String get label {
    switch (this) {
      case GameMode.solo: return 'SOLO';
      case GameMode.duel: return 'DUEL';
    }
  }
}

enum TournamentRounds {
  three(3),
  five(5),
  seven(7);

  const TournamentRounds(this.count);
  final int count;

  String get label => '$count ROUNDS';
}

// ─── Config Object ────────────────────────────────────────────────────────────

class GameConfig {
  final GameMode mode;
  final GridSize gridSize;
  final Difficulty difficulty;       // only relevant for solo mode
  final TimerOption timerOption;
  final bool isTournament;
  final TournamentRounds tournamentRounds;
  final bool isTiebreaker;           // used internally for tiebreaker rounds
  final TimerOption tiebreakerTimer; // reduced timer for tiebreaker

  const GameConfig({
    required this.mode,
    this.gridSize = GridSize.small,
    this.difficulty = Difficulty.medium,
    this.timerOption = TimerOption.off,
    this.isTournament = false,
    this.tournamentRounds = TournamentRounds.five,
    this.isTiebreaker = false,
    this.tiebreakerTimer = TimerOption.ten,
  });

  /// Returns the effective timer seconds (tiebreaker overrides normal timer).
  int get effectiveTimerSeconds {
    if (isTiebreaker) return tiebreakerTimer.seconds;
    return timerOption.seconds;
  }

  GameConfig copyWith({
    GameMode? mode,
    GridSize? gridSize,
    Difficulty? difficulty,
    TimerOption? timerOption,
    bool? isTournament,
    TournamentRounds? tournamentRounds,
    bool? isTiebreaker,
    TimerOption? tiebreakerTimer,
  }) {
    return GameConfig(
      mode: mode ?? this.mode,
      gridSize: gridSize ?? this.gridSize,
      difficulty: difficulty ?? this.difficulty,
      timerOption: timerOption ?? this.timerOption,
      isTournament: isTournament ?? this.isTournament,
      tournamentRounds: tournamentRounds ?? this.tournamentRounds,
      isTiebreaker: isTiebreaker ?? this.isTiebreaker,
      tiebreakerTimer: tiebreakerTimer ?? this.tiebreakerTimer,
    );
  }
}
