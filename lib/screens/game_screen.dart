import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../controllers/game_controller.dart';
import '../controllers/game_session.dart';
import '../models/level_data.dart';
import '../services/sound_service.dart';
import '../widgets/balloon_cat.dart';
import '../widgets/maze_board.dart';
import '../widgets/neon_button.dart';
import 'end_screens.dart';

/// Gameplay screen matching the reference design: dark teal textured
/// background, pill header (back / LEVEL / hearts / progress % /
/// restart), streak pill, POP BALLOONS goal title, floating balloons
/// at the edges and the neon arrow board with the cat in the centre.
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
    with TickerProviderStateMixin {
  late final GameController _game;
  late final AnimationController _exitAnim;
  late final AnimationController _shakeAnim;
  String? _message;
  bool _navigated = false;

  LevelSpec get _spec => kLevels[widget.levelNumber - 1];
  GameSession get _session => _game.session;

  @override
  void initState() {
    super.initState();
    _game = GameController(spec: _spec, app: widget.app, sound: widget.sound);
    _exitAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _onExitDone();
      });
    _shakeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _onShakeDone();
      });
  }

  @override
  void dispose() {
    _exitAnim.dispose();
    _shakeAnim.dispose();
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
    final finishedAll = await widget.app.recordWin(
      levelNumber: widget.levelNumber,
      earnedStars: _session.stars,
    );
    if (!mounted) return;
    final hasNext = widget.levelNumber < kLevels.length;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CompleteScreen(
          app: widget.app,
          levelNumber: widget.levelNumber,
          stars: _session.stars,
          balloonsPopped: _session.balloonsPopped,
          totalBalloons: _session.totalBalloons,
          crownBonus: _session.crownBonus,
          finishedAll: finishedAll,
          onNext: hasNext
              ? () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => GameScreen(
                        app: widget.app,
                        sound: widget.sound,
                        levelNumber: widget.levelNumber + 1,
                      ),
                    ),
                  )
              : null,
          onReplay: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => GameScreen(
                app: widget.app,
                sound: widget.sound,
                levelNumber: widget.levelNumber,
              ),
            ),
          ),
          onHome: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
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
          levelNumber: widget.levelNumber,
          balloonsPopped: _session.balloonsPopped,
          totalBalloons: _session.totalBalloons,
          onRetry: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => GameScreen(
                app: widget.app,
                sound: widget.sound,
                levelNumber: widget.levelNumber,
              ),
            ),
          ),
          onHome: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    );
  }

  void _restart() {
    _exitAnim.stop();
    _shakeAnim.stop();
    setState(() => _message = null);
    _game.restart();
  }

  Future<void> _pause() async {
    if (_game.isAnimating) return;
    final action = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => PauseScreen(app: widget.app),
      ),
    );
    if (!mounted) return;
    if (action == 'restart') {
      _restart();
    } else if (action == 'home') {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _hint() {
    final ok = _game.useHint();
    setState(() {
      _message = ok ? null : widget.app.strings.noHintsLeft;
    });
  }

  // --- Reference-design header pieces ---

  Widget _circleButton(IconData icon, VoidCallback onPressed, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: kPillFill,
        shape: const CircleBorder(side: BorderSide(color: kMint, width: 1.6)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: kMint, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _pill({required Widget child}) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: kPillFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kMint, width: 1.6),
      ),
      child: Center(child: child),
    );
  }

  Widget _header() {
    final s = widget.app.strings;
    return Row(
      children: [
        _circleButton(
          Icons.chevron_left,
          () => Navigator.of(context).pop(),
          s.home,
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    '${widget.levelNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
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
                      color: i < _session.hearts
                          ? kHeartRed
                          : const Color(0xFF5E7A72),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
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
                        backgroundColor: const Color(0xFF13473C),
                        valueColor: const AlwaysStoppedAnimation(kMint),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _circleButton(Icons.refresh, _restart, s.restart),
      ],
    );
  }

  Widget _streakPill() {
    final s = widget.app.strings;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: kPillFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kMint, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department,
            color: Color(0xFFFF9F2E),
            size: 19,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              s.streakMessage(_session.streak),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalTitle() {
    final s = widget.app.strings;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${s.popBalloons} • ${_session.balloonsPopped}/${_session.totalBalloons} (+3 ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          Icon(
            Icons.workspace_premium,
            size: 22,
            color: _session.crownBonus > 0
                ? const Color(0xFFFFD93B)
                : const Color(0xFF8FA8A0),
          ),
          const Text(
            ')',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionRow() {
    final s = widget.app.strings;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Material(
          color: kPillFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFFFD93B), width: 1.4),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _hint,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    color: Color(0xFFFFD93B),
                    size: 19,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${s.hint} • ${_session.hintsLeft}',
                    style: const TextStyle(
                      color: Colors.white,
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
          color: kPillFill,
          shape: const CircleBorder(side: BorderSide(color: kMint)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _pause,
            child: Tooltip(
              message: s.pause,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.pause, color: kMint, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Stack(
          children: [
            // Floating balloons at the edges, like the reference.
            const Positioned(
              left: -6,
              top: 150,
              child: BalloonWidget(color: Color(0xFFFF3B6B), size: 38),
            ),
            const Positioned(
              left: -4,
              top: 300,
              child: BalloonWidget(color: Color(0xFF2EE66B), size: 38),
            ),
            const Positioned(
              right: -6,
              top: 270,
              child: BalloonWidget(color: Color(0xFFB388FF), size: 38),
            ),
            const Positioned(
              left: 6,
              bottom: 90,
              child: BalloonWidget(color: Color(0xFFFF7AC6), size: 36),
            ),
            const Positioned(
              right: 26,
              bottom: 26,
              child: BalloonWidget(color: Color(0xFFFFD93B), size: 36),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Obx(() {
                    // Read observables synchronously so Obx tracks them.
                    _game.revision.value;
                    widget.app.bangla.value;
                    return Column(
                      children: [
                        _header(),
                        const SizedBox(height: 12),
                        _streakPill(),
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
                                    style: const TextStyle(
                                      color: Color(0xFFFFD54F),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_exitAnim, _shakeAnim]),
                            builder: (context, _) => ArrowBoard(
                              session: _session,
                              onTapCell: _onTapCell,
                              exitingArrow: _game.exitingArrow.value,
                              exitProgress: _exitAnim.value,
                              shakingId: _game.shakingId.value,
                              shakeProgress: _shakeAnim.value,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
