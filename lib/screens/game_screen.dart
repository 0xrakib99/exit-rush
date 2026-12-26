import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../controllers/game_controller.dart';
import '../controllers/game_session.dart';
import '../core/time_format.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/maze_board.dart';
import '../widgets/app_ui.dart';
import 'end_screens.dart';
import 'settings_screen.dart';

/// Gameplay screen: top bar (restart / theme / stars / settings),
/// header (back / LEVEL / hearts / progress %), streak line,
/// clear-arrows goal, dotted-grid colourful arrow board and a
/// zoom slider at the bottom.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.app,
    required this.sound,
    required this.levelNumber,
  });

  final AppController app;
  final SoundService sound;
  final int levelNumber;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final GameController _game;
  late final AnimationController _exitAnim;
  late final AnimationController _shakeAnim;
  late final Ticker _clockTicker;
  String? _message;
  bool _navigated = false;

  /// Board zoom (1.0–2.0) from the bottom slider / pinch.
  double _zoom = 1;
  bool _showDots = true;
  Size _boardSize = Size.zero;
  final TransformationController _boardTransform = TransformationController();

  /// True while the pause screen is open (timer already paused).
  bool _inPauseScreen = false;

  /// True when WE paused the timer because the app went to the
  /// background, so it should resume when the app returns.
  bool _pausedByBackground = false;

  LevelSpec get _spec => kLevels[widget.levelNumber - 1];
  GameSession get _session => _game.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game = GameController(spec: _spec, app: widget.app, sound: widget.sound);
    // Refresh the mm:ss pill; the elapsed value itself comes from
    // the segment-based LevelTimer, so background time never counts.
    _clockTicker = createTicker((_) => _game.syncElapsed())..start();
    _exitAnim =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 550),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _onExitDone();
        });
    _shakeAnim =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 420),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _onShakeDone();
        });
  }

  @override
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_pausedByBackground && !_inPauseScreen && !_navigated) {
        _game.resumeTimer();
      }
      _pausedByBackground = false;
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      if (_game.timer.isRunning) {
        _game.pauseTimer();
        _pausedByBackground = true;
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTicker.dispose();
    _game.stopTimer();
    _exitAnim.dispose();
    _shakeAnim.dispose();
    _boardTransform.dispose();
    super.dispose();
  }

  void _onTapCell(GridPos cell) {
    final result = _game.tapCell(cell);
    final s = widget.app.strings;
    setState(() {
      _message = result == TapResult.blocked ? s.blocked : null;
    });
    if (result == TapResult.cleared) {
      _exitAnim.forward(from: 0);
    } else if (result == TapResult.blocked) {
      _shakeAnim.forward(from: 0);
    }
  }

  Future<void> _onExitDone() async {
    _game.finishExitAnimation();
    if (_session.status != GameStatus.won || _navigated || !mounted) return;
    _navigated = true;
    widget.sound.play(GameSound.win);
    final completionMs = _game.timer.elapsedMs;
    final result = await widget.app.recordWin(
      levelNumber: widget.levelNumber,
      earnedStars: _session.stars,
      elapsedMs: completionMs,
      crownBonus: _session.crownBonus,
    );
    if (!mounted) return;
    // CompleteScreen navigates with its own live context (v4 fix:
    // callbacks capturing this context die with this screen).
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CompleteScreen(
          app: widget.app,
          sound: widget.sound,
          levelNumber: widget.levelNumber,
          stars: _session.stars,
          arrowsCleared: _session.arrowsCleared,
          totalArrows: _session.totalArrows,
          crownBonus: _session.crownBonus,
          finishedAll: result.finishedAll,
          completionTimeMs: completionMs,
          bestTimeMs: result.bestTimeMs,
          isNewBest: result.isNewBest,
          coinsEarned: result.coinsEarned,
          coinBalance: result.coinBalance,
        ),
      ),
    );
  }

  void _onShakeDone() {
    _game.finishShakeAnimation();
    if (_session.status != GameStatus.lost || _navigated || !mounted) return;
    _navigated = true;
    widget.sound.play(GameSound.lose);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameOverScreen(
          app: widget.app,
          sound: widget.sound,
          levelNumber: widget.levelNumber,
          arrowsCleared: _session.arrowsCleared,
          totalArrows: _session.totalArrows,
          elapsedTimeMs: _game.timer.elapsedMs,
        ),
      ),
    );
  }

  Future<void> _confirmRestart() async {
    if (!widget.app.confirmRestart.value) {
      _restart();
      return;
    }
    final s = widget.app.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.restartConfirmTitle),
        content: Text(s.restartConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(s.restart),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _restart();
  }

  void _restart() {
    _exitAnim.stop();
    _shakeAnim.stop();
    setState(() => _message = null);
    _game.restart();
  }

  Future<void> _pause() async {
    if (_game.isAnimating) return;
    _game.pauseTimer();
    _inPauseScreen = true;
    final action = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => PauseScreen(app: widget.app)),
    );
    _inPauseScreen = false;
    if (!mounted) return;
    if (action == 'restart') {
      _restart();
    } else if (action == 'home') {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      // Resume (or back button): the clock runs again, unless the
      // app is currently backgrounded.
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _game.resumeTimer();
      } else {
        _pausedByBackground = true;
      }
    }
  }

  void _hint() {
    final ok = _game.useHint();
    setState(() {
      _message = ok ? null : widget.app.strings.noHintsLeft;
    });
  }

  // --- Reference-design header pieces ---

  Widget _circleButton(
    IconData icon,
    VoidCallback onPressed,
    String tooltip, {
    Key? key,
  }) {
    final p = paletteOf(context);
    return Tooltip(
      key: key,
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: CircleBorder(side: BorderSide(color: p.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: p.text, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _pill({required Widget child}) {
    final p = paletteOf(context);
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Center(child: child),
    );
  }

  Future<void> _openSettings() async {
    if (_game.isAnimating) return;
    _game.pauseTimer();
    _inPauseScreen = true;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SettingsScreen(app: widget.app)),
    );
    _inPauseScreen = false;
    if (!mounted) return;
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _game.resumeTimer();
    } else {
      _pausedByBackground = true;
    }
  }

  void _setZoom(double value) {
    final zoom = value.clamp(1.0, 2.0);
    setState(() => _zoom = zoom);
    final size = _boardSize;
    _boardTransform.value = Matrix4.identity()
      ..translateByDouble(
        size.width * (1 - zoom) / 2,
        size.height * (1 - zoom) / 2,
        0,
        1,
      )
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  /// Screenshot-style top bar: restart + theme on the left, stars
  /// in the centre, settings gear at the top-right.
  Widget _topBar() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return Row(
      children: [
        _circleButton(
          Icons.refresh,
          _confirmRestart,
          s.restart,
          key: const ValueKey('game-restart'),
        ),
        const SizedBox(width: 8),
        _circleButton(
          Icons.palette_outlined,
          () => widget.app.setDarkTheme(!widget.app.darkTheme.value),
          s.appearance,
          key: const ValueKey('game-theme'),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.star,
                  key: ValueKey('game-star-$i'),
                  size: 30,
                  color: i < _session.hearts ? p.gold : p.border,
                ),
            ],
          ),
        ),
        _circleButton(
          Icons.settings,
          _openSettings,
          s.settings,
          key: const ValueKey('game-settings'),
        ),
      ],
    );
  }

  /// Bottom bar: dot-grid toggle, zoom slider, zoom reset.
  Widget _zoomBar() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('board-grid-toggle'),
            tooltip: s.gridDots,
            icon: Icon(Icons.grid_4x4, color: _showDots ? p.accent : p.faint),
            onPressed: () => setState(() => _showDots = !_showDots),
          ),
          IconButton(
            key: const ValueKey('board-zoom-out'),
            tooltip: s.zoom,
            icon: Icon(Icons.remove_circle_outline, color: p.text),
            onPressed: () => _setZoom(_zoom - 0.25),
          ),
          Expanded(
            child: Slider(
              key: const ValueKey('board-zoom'),
              value: _zoom,
              min: 1,
              max: 2,
              onChanged: _setZoom,
            ),
          ),
          IconButton(
            key: const ValueKey('board-zoom-in'),
            tooltip: s.zoom,
            icon: Icon(Icons.add_circle_outline, color: p.text),
            onPressed: () => _setZoom(_zoom + 0.25),
          ),
          IconButton(
            key: const ValueKey('board-zoom-reset'),
            tooltip: s.zoom,
            icon: Icon(Icons.search, color: p.text),
            onPressed: () => _setZoom(1),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return Row(
      children: [
        _circleButton(
          Icons.chevron_left,
          () => Navigator.of(context).pop(),
          s.home,
          key: const ValueKey('game-back'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _pill(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.levelCaps,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    '${widget.levelNumber}',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: _pill(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Icon(
                      i < _session.hearts
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 24,
                      color: i < _session.hearts ? p.danger : p.faint,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: _pill(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_session.progressPercent}%',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 52,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _session.progressPercent / 100,
                        minHeight: 6,
                        backgroundColor: p.progressTrack,
                        valueColor: AlwaysStoppedAnimation(p.accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _streakPill() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department, color: p.orange, size: 19),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              s.streakMessage(_session.streak),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.text,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timerPill() {
    final p = paletteOf(context);
    return Container(
      key: const ValueKey('game-timer'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, color: p.accent, size: 19),
          const SizedBox(width: 6),
          Obx(
            () => Text(
              formatElapsed(Duration(seconds: _game.elapsedSeconds.value)),
              style: TextStyle(
                color: p.text,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalTitle() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${s.clearArrows} • ${_session.arrowsCleared}/${_session.totalArrows} (+3 ',
            style: TextStyle(
              color: p.text,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          Icon(
            Icons.workspace_premium,
            size: 22,
            color: _session.crownBonus > 0 ? p.gold : p.faint,
          ),
          Text(
            ')',
            style: TextStyle(
              color: p.text,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow() {
    final p = paletteOf(context);
    final s = widget.app.strings;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Material(
          key: const ValueKey('game-hint'),
          color: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: p.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _hint,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lightbulb_outline, color: p.gold, size: 19),
                  const SizedBox(width: 6),
                  Text(
                    '${s.hint} • ${_session.hintsLeft}',
                    style: TextStyle(
                      color: p.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          key: const ValueKey('game-pause'),
          color: p.surface,
          shape: CircleBorder(side: BorderSide(color: p.border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _pause,
            child: Tooltip(
              message: s.pause,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.pause, color: p.text, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Obx(() {
                // Read observables synchronously so Obx tracks them.
                _game.revision.value;
                widget.app.bangla.value;
                widget.app.showTimer.value;
                widget.app.darkTheme.value;
                return Column(
                  children: [
                    _topBar(),
                    const SizedBox(height: 10),
                    _header(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: _streakPill()),
                        if (widget.app.showTimer.value) ...[
                          const SizedBox(width: 8),
                          _timerPill(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    _goalTitle(),
                    const SizedBox(height: 10),
                    _actionRow(),
                    SizedBox(
                      height: 32,
                      child: Center(
                        child: _message == null
                            ? const SizedBox.shrink()
                            : Text(
                                _message!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: p.gold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final height = width * _spec.rows / _spec.cols;
                        _boardSize = Size(width, height);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: width,
                            height: height,
                            child: InteractiveViewer(
                              transformationController: _boardTransform,
                              minScale: 1,
                              maxScale: 2,
                              panEnabled: _zoom > 1,
                              onInteractionUpdate: (_) {
                                final scale = _boardTransform.value
                                    .getMaxScaleOnAxis();
                                if ((scale - _zoom).abs() > 0.01) {
                                  setState(() => _zoom = scale.clamp(1.0, 2.0));
                                }
                              },
                              child: AnimatedBuilder(
                                animation: Listenable.merge([
                                  _exitAnim,
                                  _shakeAnim,
                                ]),
                                builder: (context, _) => ArrowBoard(
                                  session: _session,
                                  onTapCell: _onTapCell,
                                  exitingArrow: _game.exitingArrow.value,
                                  exitProgress: _exitAnim.value,
                                  shakingId: _game.shakingId.value,
                                  shakeProgress: _shakeAnim.value,
                                  showDots: _showDots,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _zoomBar(),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
