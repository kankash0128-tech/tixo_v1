/// TournamentProvider — manages a multi-round tournament session.
/// Wraps GameProvider and advances rounds automatically.
library;

import 'package:flutter/foundation.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../models/tournament_state.dart';

class TournamentProvider extends ChangeNotifier {
  TournamentState? _tournament;
  TournamentState? get tournament => _tournament;

  bool get isActive => _tournament != null && !_tournament!.isComplete;
  bool get isComplete => _tournament?.isComplete ?? false;

  GameConfig? get currentRoundConfig => _tournament?.currentRoundConfig;

  void startTournament(GameConfig config) {
    _tournament = TournamentState.initial(config);
    notifyListeners();
  }

  /// Called when a game round ends with [result].
  void recordRound(GameResult result) {
    if (_tournament == null) return;
    _tournament = _tournament!.recordRound(result);
    notifyListeners();
  }

  /// Returns the effective config for the next round
  /// (accounting for tiebreaker timer adjustments).
  GameConfig effectiveConfigForNextRound() {
    final t = _tournament!;
    if (t.isTiebreaker) {
      return t.config.copyWith(
        isTiebreaker: true,
        timerOption: t.tiebreakerTimer,
      );
    }
    return t.config;
  }

  void reset() {
    _tournament = null;
    notifyListeners();
  }
}
