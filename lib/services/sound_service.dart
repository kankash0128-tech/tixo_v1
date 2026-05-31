/// Tixo Sound Service
///
/// Singleton service that plays all in-game sound effects.
/// Uses audioplayers package for low-latency WAV playback.
///
/// Sounds:
///   tap.wav           — player places X or O
///   win.wav           — current player wins (solo: "you win")
///   lose.wav          — player loses (solo mode only)
///   draw.wav          — game ends in a draw
///   timer_tick.wav    — per-second timer countdown
///   timer_danger.wav  — last 3 seconds urgent pulse
///   button.wav        — UI button / menu press
///   tournament_win.wav — tournament champion result
///
/// Sound can be muted via [setSoundEnabled] — preference is persisted.
library;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Asset paths ──────────────────────────────────────────────────────────────
const _tap            = 'sounds/tap.wav';
const _win            = 'sounds/win.wav';
const _lose           = 'sounds/lose.wav';
const _draw           = 'sounds/draw.wav';
const _timerTick      = 'sounds/timer_tick.wav';
const _timerDanger    = 'sounds/timer_danger.wav';
const _button         = 'sounds/button.wav';
const _tournamentWin  = 'sounds/tournament_win.wav';

const _kPrefSound = 'pref_sound_enabled';

class SoundService extends ChangeNotifier {
  // ── Singleton ──────────────────────────────────────────────────────────────
  SoundService._();
  static final SoundService instance = SoundService._();

  // ── State ─────────────────────────────────────────────────────────────────
  bool _enabled = true;
  bool get isEnabled => _enabled;

  // ── Dedicated players per category ───────────────────────────────────────
  final AudioPlayer _sfx      = AudioPlayer();
  final AudioPlayer _uiPlayer = AudioPlayer();

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_kPrefSound) ?? true;

    // Set players to low-latency mode
    await _sfx.setPlayerMode(PlayerMode.lowLatency);
    await _uiPlayer.setPlayerMode(PlayerMode.lowLatency);
  }

  // ── Toggle ─────────────────────────────────────────────────────────────────

  Future<void> setSoundEnabled(bool value) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPrefSound, value);
    notifyListeners();
  }

  void toggleSound() => setSoundEnabled(!_enabled);

  // ── Playback helpers ───────────────────────────────────────────────────────

  Future<void> _play(String asset, {double volume = 1.0}) async {
    if (!_enabled) return;
    try {
      await _sfx.play(AssetSource(asset), volume: volume);
    } catch (e) {
      debugPrint('[SoundService] Error playing $asset: $e');
    }
  }

  Future<void> _playUi(String asset, {double volume = 0.8}) async {
    if (!_enabled) return;
    try {
      await _uiPlayer.play(AssetSource(asset), volume: volume);
    } catch (e) {
      debugPrint('[SoundService] Error playing $asset: $e');
    }
  }

  // ── Public API — call these from game logic / widgets ─────────────────────

  /// Player placed a mark on the board.
  Future<void> playTap()           => _play(_tap,           volume: 0.85);

  /// Player wins a game (non-tournament) or wins a tournament round.
  Future<void> playWin()           => _play(_win,           volume: 1.0);

  /// Player loses (solo mode) or loses a tournament round.
  Future<void> playLose()          => _play(_lose,          volume: 1.0);

  /// Game ends in a draw.
  Future<void> playDraw()          => _play(_draw,          volume: 0.9);

  /// Timer countdown tick (called each second when timer is on).
  Future<void> playTimerTick()     => _play(_timerTick,     volume: 0.55);

  /// Timer is in danger zone (< 3 seconds remaining).
  Future<void> playTimerDanger()   => _play(_timerDanger,   volume: 0.75);

  /// UI button pressed (home screen, config screen).
  Future<void> playButton()        => _playUi(_button,      volume: 0.7);

  /// Tournament champion — plays at the tournament results screen.
  Future<void> playTournamentWin() => _play(_tournamentWin, volume: 1.0);

  // ── Cleanup ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _sfx.dispose();
    _uiPlayer.dispose();
    super.dispose();
  }
}
