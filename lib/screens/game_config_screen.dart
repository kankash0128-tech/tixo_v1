import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/game_config.dart';
import '../providers/game_provider.dart';
import '../providers/tournament_provider.dart';
import '../services/purchase_service.dart';
import '../services/sound_service.dart';
import '../widgets/tixo_button.dart';
import 'game_screen.dart';
import 'tournament_screen.dart';
import 'unlock_screen.dart';

class GameConfigScreen extends StatefulWidget {
  final GameMode initialMode;
  final bool isTournament;

  const GameConfigScreen({
    super.key,
    required this.initialMode,
    this.isTournament = false,
  });

  @override
  State<GameConfigScreen> createState() => _GameConfigScreenState();
}

class _GameConfigScreenState extends State<GameConfigScreen> {
  late GameMode _mode;
  GridSize _grid        = GridSize.small;
  Difficulty _diff      = Difficulty.medium;
  TimerOption _timer    = TimerOption.off;
  TournamentRounds _rounds = TournamentRounds.five;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  void _start() {
    final isPremium = context.read<PurchaseService>().isPremium;

    // Gate premium grid sizes
    if (!isPremium && _grid != GridSize.small) {
      _showUnlock(context, _grid.label);
      return;
    }

    // Gate tournament mode
    if (!isPremium && widget.isTournament) {
      _showUnlock(context, 'Tournament Mode');
      return;
    }

    SoundService.instance.playButton();
    final config = GameConfig(
      mode: _mode,
      gridSize: _grid,
      difficulty: _diff,
      timerOption: _timer,
      isTournament: widget.isTournament,
      tournamentRounds: _rounds,
    );

    if (widget.isTournament) {
      context.read<TournamentProvider>().startTournament(config);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TournamentScreen()),
      );
    } else {
      context.read<GameProvider>().startGame(config);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const GameScreen()),
      );
    }
  }

  void _showUnlock(BuildContext context, String featureName) {
    SoundService.instance.playButton();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UnlockScreen(featureName: featureName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(widget.isTournament ? 'TOURNAMENT SETUP' : 'GAME SETUP'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Mode selector ──
              _sectionLabel('GAME MODE'),
              const SizedBox(height: 8),
              _SegmentRow<GameMode>(
                options: GameMode.values,
                selected: _mode,
                label: (m) => m.label,
                onSelect: (m) => setState(() => _mode = m),
              ),
              const SizedBox(height: 24),

              // ── Grid size ──
              _sectionLabel('GRID SIZE'),
              const SizedBox(height: 8),
              Consumer<PurchaseService>(
                builder: (context, purchase, _) {
                  return _LockedSegmentRow<GridSize>(
                    options: GridSize.values,
                    selected: _grid,
                    label: (g) => g.label,
                    isLocked: (g) => !purchase.isPremium && g != GridSize.small,
                    onSelect: (g) => setState(() => _grid = g),
                  );
                },
              ),
              const SizedBox(height: 4),
              Consumer<PurchaseService>(
                builder: (context, purchase, _) {
                  if (purchase.isPremium) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2),
                    child: Row(
                      children: [
                        Icon(Icons.lock_rounded,
                            size: 11, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          '5×5 and 7×7 require Premium',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // ── Difficulty (solo only) ──
              if (_mode == GameMode.solo) ...[
                _sectionLabel('DIFFICULTY'),
                const SizedBox(height: 8),
                _SegmentRow<Difficulty>(
                  options: Difficulty.values,
                  selected: _diff,
                  label: (d) => d.label,
                  onSelect: (d) => setState(() => _diff = d),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    _diff.description,
                    style: TextStyle(
                      color: AppColors.textMid,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Timer ──
              _sectionLabel('MOVE TIMER'),
              const SizedBox(height: 8),
              _SegmentRow<TimerOption>(
                options: TimerOption.values,
                selected: _timer,
                label: (t) => t.label,
                onSelect: (t) => setState(() => _timer = t),
              ),
              const SizedBox(height: 24),

              // ── Tournament rounds ──
              if (widget.isTournament) ...[
                _sectionLabel('NUMBER OF ROUNDS'),
                const SizedBox(height: 8),
                _SegmentRow<TournamentRounds>(
                  options: TournamentRounds.values,
                  selected: _rounds,
                  label: (r) => r.label,
                  onSelect: (r) => setState(() => _rounds = r),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Tiebreaker activates if scores are equal after all rounds',
                    style: TextStyle(
                      color: AppColors.textMid,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Summary card ──
              _SummaryCard(
                mode: _mode,
                grid: _grid,
                diff: _diff,
                timer: _timer,
                isTournament: widget.isTournament,
                rounds: _rounds,
              ),
              const SizedBox(height: 24),

              // ── Start button ──
              TixoButton(
                label: widget.isTournament
                    ? 'START TOURNAMENT'
                    : 'START GAME',
                icon: Icons.play_arrow_rounded,
                onTap: _start,
              )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 300.ms),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.textMid,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }
}

// ─── Generic segmented row ────────────────────────────────────────────────────

class _SegmentRow<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final void Function(T) onSelect;

  const _SegmentRow({
    required this.options,
    required this.selected,
    required this.label,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cellEmpty,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cellBorder, width: 1.5),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  label(opt),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Locked segmented row (premium-aware) ────────────────────────────────────

class _LockedSegmentRow<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final bool Function(T) isLocked;
  final void Function(T) onSelect;

  const _LockedSegmentRow({
    required this.options,
    required this.selected,
    required this.label,
    required this.isLocked,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cellEmpty,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cellBorder, width: 1.5),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          final locked     = isLocked(opt);

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: locked
                          ? Colors.transparent
                          : isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isSelected && !locked
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : [],
                    ),
                    child: Text(
                      label(opt),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: locked
                            ? AppColors.textLight.withValues(alpha: 0.5)
                            : isSelected
                                ? Colors.white
                                : AppColors.textDark,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  // Lock badge top-right
                  if (locked)
                    Positioned(
                      top: 2,
                      right: 4,
                      child: Icon(
                        Icons.lock_rounded,
                        size: 10,
                        color: AppColors.accent,
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Summary card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final GameMode mode;
  final GridSize grid;
  final Difficulty diff;
  final TimerOption timer;
  final bool isTournament;
  final TournamentRounds rounds;

  const _SummaryCard({
    required this.mode,
    required this.grid,
    required this.diff,
    required this.timer,
    required this.isTournament,
    required this.rounds,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GAME SUMMARY',
            style: TextStyle(
              color: AppColors.textMid,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(Icons.grid_on, grid.label),
              _chip(Icons.timer, timer.isEnabled ? timer.label : 'No timer'),
              if (mode == GameMode.solo)
                _chip(Icons.psychology, diff.label),
              if (isTournament)
                _chip(Icons.emoji_events, rounds.label),
              _chip(
                mode == GameMode.solo ? Icons.person : Icons.people,
                mode == GameMode.solo ? '1 Player' : '2 Players',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Win ${grid.winLength} in a row to claim victory',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.cellEmpty,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cellBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
