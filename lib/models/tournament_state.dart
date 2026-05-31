/// Tournament management model.
library;

import 'game_config.dart';
import 'game_state.dart';

// ─── Round Result ─────────────────────────────────────────────────────────────

enum RoundOutcome { player1, player2, draw, pending }

class RoundRecord {
  final int roundNumber;
  final RoundOutcome outcome;
  final bool wasTiebreaker;

  const RoundRecord({
    required this.roundNumber,
    required this.outcome,
    this.wasTiebreaker = false,
  });
}

// ─── Tournament Phase ─────────────────────────────────────────────────────────

enum TournamentPhase {
  playing,    // regular rounds in progress
  tiebreaker, // equal score, tiebreaker round
  completed,  // all rounds done, winner determined
}

// ─── TournamentState ─────────────────────────────────────────────────────────

class TournamentState {
  final GameConfig config;
  final int totalRounds;
  final int currentRound;
  final int player1Wins;
  final int player2Wins;
  final int draws;
  final List<RoundRecord> records;
  final TournamentPhase phase;
  final int? overallWinner; // 1, 2, or null (draw)
  final int tiebreakerCount; // how many tiebreakers have occurred

  const TournamentState({
    required this.config,
    required this.totalRounds,
    this.currentRound = 1,
    this.player1Wins = 0,
    this.player2Wins = 0,
    this.draws = 0,
    this.records = const [],
    this.phase = TournamentPhase.playing,
    this.overallWinner,
    this.tiebreakerCount = 0,
  });

  factory TournamentState.initial(GameConfig config) {
    return TournamentState(
      config: config,
      totalRounds: config.tournamentRounds.count,
    );
  }

  bool get isComplete => phase == TournamentPhase.completed;
  bool get isTiebreaker => phase == TournamentPhase.tiebreaker;

  int get roundsPlayed => records.length;

  /// Returns true if all regular rounds are done and scores are tied.
  bool get isRegularRoundsTied =>
      roundsPlayed >= totalRounds && player1Wins == player2Wins;

  /// The effective game config for the current round
  /// (tiebreaker rounds use reduced timer).
  GameConfig get currentRoundConfig {
    if (isTiebreaker) {
      return config.copyWith(isTiebreaker: true);
    }
    return config;
  }

  /// Reduced tiebreaker timer — half the original, minimum 5 seconds.
  TimerOption get tiebreakerTimer {
    final original = config.timerOption.seconds;
    if (original == 0) return TimerOption.ten; // default tiebreaker timer
    final half = (original / 2).ceil();
    if (half <= 10) return TimerOption.ten;
    if (half <= 15) return TimerOption.fifteen;
    return TimerOption.twenty;
  }

  TournamentState recordRound(GameResult result) {
    final outcome = _outcomeFrom(result);
    final newRecord = RoundRecord(
      roundNumber: currentRound,
      outcome: outcome,
      wasTiebreaker: isTiebreaker,
    );
    final newRecords = [...records, newRecord];

    int p1 = player1Wins + (outcome == RoundOutcome.player1 ? 1 : 0);
    int p2 = player2Wins + (outcome == RoundOutcome.player2 ? 1 : 0);
    int d  = draws       + (outcome == RoundOutcome.draw     ? 1 : 0);

    // Determine next phase
    TournamentPhase nextPhase;
    int? winner;
    // Increment tiebreaker count only when finishing a tiebreaker round
    final newTiebreakerCount = this.tiebreakerCount + (isTiebreaker ? 1 : 0);

    if (isTiebreaker) {
      // After a tiebreaker: if still tied → play another tiebreaker
      if (p1 == p2) {
        nextPhase = TournamentPhase.tiebreaker;
      } else {
        nextPhase = TournamentPhase.completed;
        winner = p1 > p2 ? 1 : 2;
      }
    } else {
      final played = newRecords.length;
      if (played >= totalRounds) {
        // All regular rounds done — check for tie
        if (p1 == p2) {
          nextPhase = TournamentPhase.tiebreaker;
        } else {
          nextPhase = TournamentPhase.completed;
          winner = p1 > p2 ? 1 : 2;
        }
      } else {
        nextPhase = TournamentPhase.playing;
      }
    }

    return TournamentState(
      config: config,
      totalRounds: totalRounds,
      currentRound: currentRound + 1,
      player1Wins: p1,
      player2Wins: p2,
      draws: d,
      records: newRecords,
      phase: nextPhase,
      overallWinner: winner,
      tiebreakerCount: newTiebreakerCount,
    );
  }

  RoundOutcome _outcomeFrom(GameResult result) {
    switch (result.winnerIndex) {
      case 1: return RoundOutcome.player1;
      case 2: return RoundOutcome.player2;
      default: return RoundOutcome.draw;
    }
  }

  @override
  String toString() =>
      'Tournament(round=$currentRound/$totalRounds, '
      'p1=$player1Wins, p2=$player2Wins, draws=$draws, phase=$phase)';
}
