import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/app_controller.dart';
import '../controllers/game_session.dart';
import '../models/level_data.dart';
import '../widgets/dpad.dart';
import '../widgets/maze_board.dart';
import '../widgets/neon_button.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.controller,
    required this.levelNumber,
  });

  final AppController controller;
  final int levelNumber;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameSession _session;
  Timer? _clock;
  Timer? _enemyTimer;
  bool _dialogShown = false;
  String? _message;

  LevelData get _level => kLevels[widget.levelNumber - 1];

  @override
  void initState() {
    super.initState();
    _session = GameSession(_level);
    _startTimers();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _enemyTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _clock?.cancel();
    _enemyTimer?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _session.status != GameStatus.playing) return;
      final timeUp = _session.tickSecond();
      setState(() {});
      if (timeUp) _showLoseDialog(timeUp: true);
    });
    // Enemies get a little faster on later levels.
    final enemyMs = 700 - (widget.levelNumber * 18).clamp(0, 220);
    _enemyTimer = Timer.periodic(Duration(milliseconds: enemyMs), (_) {
      if (!mounted || _session.status != GameStatus.playing) return;
      final caught = _session.tickEnemies();
      setState(() {});
      if (caught) _onCaught();
    });
  }

  void _restart() {
    setState(() {
      _session = GameSession(_level);
      _dialogShown = false;
      _message = null;
    });
    _startTimers();
  }

  void _feedback({bool alert = false}) {
    if (widget.controller.sound) {
      SystemSound.play(alert ? SystemSoundType.alert : SystemSoundType.click);
    }
    if (widget.controller.vibration) {
      if (alert) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _move(GridPos direction) {
    if (_session.status != GameStatus.playing) return;
    final result = _session.move(direction);
    final s = widget.controller.strings;
    setState(() {
      _message = switch (result) {
        MoveResult.blockedLocked => s.keyNeeded,
        MoveResult.collectedKey => s.keyFound,
        MoveResult.hitEnemy => s.caughtByEnemy,
        _ => null,
      };
    });
    switch (result) {
      case MoveResult.blockedWall:
      case MoveResult.blockedLocked:
        _feedback(alert: true);
      case MoveResult.collectedCoin:
      case MoveResult.collectedKey:
      case MoveResult.moved:
        _feedback();
      case MoveResult.hitEnemy:
        _onCaught();
      case MoveResult.won:
        _onWin();
      case MoveResult.ignored:
        break;
    }
  }

  void _onCaught() {
    _feedback(alert: true);
    if (_session.status == GameStatus.lost) {
      _showLoseDialog(timeUp: false);
    } else {
      setState(() => _message = widget.controller.strings.caughtByEnemy);
    }
  }

  Future<void> _onWin() async {
    _feedback();
    final finishedAll = await widget.controller.recordWin(
      levelNumber: widget.levelNumber,
      earnedStars: _session.stars,
      elapsedSeconds: _session.elapsed,
    );
    if (!mounted || _dialogShown) return;
    _dialogShown = true;
    final s = widget.controller.strings;
    final hasNext = widget.levelNumber < kLevels.length;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.youEscaped, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    Icons.star,
                    size: 40,
                    color: i < _session.stars
                        ? const Color(0xFFFFCA28)
                        : const Color(0xFFB0BEC5),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('${s.time}: ${_session.elapsed}s'),
            Text(
              '${s.coins}: ${_session.coinsCollected}/${_session.totalCoins}',
            ),
            Text('${s.moves}: ${_session.moves}'),
            if (finishedAll) ...[
              const SizedBox(height: 10),
              Text(s.allLevelsDone, textAlign: TextAlign.center),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: Text(s.home),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _restart();
            },
            child: Text(s.replay),
          ),
          if (hasNext)
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => GameScreen(
                      controller: widget.controller,
                      levelNumber: widget.levelNumber + 1,
                    ),
                  ),
                );
              },
              child: Text(s.next),
            ),
        ],
      ),
    );
  }

  Future<void> _showLoseDialog({required bool timeUp}) async {
    if (!mounted || _dialogShown) return;
    _dialogShown = true;
    _feedback(alert: true);
    final s = widget.controller.strings;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(timeUp ? s.timeUp : s.youLost, textAlign: TextAlign.center),
        content: Text(
          '${s.coins}: ${_session.coinsCollected}/${_session.totalCoins}\n'
          '${s.moves}: ${_session.moves}',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: Text(s.home),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _restart();
            },
            child: Text(s.retry),
          ),
        ],
      ),
    );
  }

  Future<void> _pause() async {
    if (_session.status != GameStatus.playing) return;
    setState(() => _session.pause());
    final s = widget.controller.strings;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.pause, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: Text(s.home),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _restart();
            },
            child: Text(s.restart),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              setState(() => _session.resume());
            },
            child: Text(s.resume),
          ),
        ],
      ),
    );
  }

  void _onSwipe(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;
    if (velocity.distance < 60) return;
    if (velocity.dx.abs() > velocity.dy.abs()) {
      _move(GridPos(velocity.dx > 0 ? 1 : -1, 0));
    } else {
      _move(GridPos(0, velocity.dy > 0 ? 1 : -1));
    }
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.strings;
    final timeColor = _session.timeLeft <= 10
        ? const Color(0xFFFF4D6D)
        : const Color(0xFF00E5A0);
    return Scaffold(
      body: NeonBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          '${s.level} ${widget.levelNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        tooltip: s.restart,
                        onPressed: _restart,
                      ),
                      IconButton(
                        icon: const Icon(Icons.pause, color: Colors.white),
                        tooltip: s.pause,
                        onPressed: _pause,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _chip(Icons.timer, '${_session.timeLeft}s', timeColor),
                      _chip(
                        Icons.monetization_on,
                        '${_session.coinsCollected}/${_session.totalCoins}',
                        const Color(0xFFFFCA28),
                      ),
                      _chip(
                        Icons.favorite,
                        '${_session.lives}',
                        const Color(0xFFFF4D6D),
                      ),
                      _chip(
                        Icons.swap_horiz,
                        '${_session.moves}',
                        const Color(0xFF00C2FF),
                      ),
                      if (_level.requiresKey)
                        _chip(
                          Icons.key,
                          _session.hasKey ? '✓' : '✗',
                          _session.hasKey
                              ? const Color(0xFF00E5A0)
                              : const Color(0xFFFFB300),
                        ),
                    ],
                  ),
                  SizedBox(
                    height: 34,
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
                  GestureDetector(
                    onHorizontalDragEnd: _onSwipe,
                    onVerticalDragEnd: _onSwipe,
                    child: MazeBoard(session: _session),
                  ),
                  const SizedBox(height: 16),
                  DPad(onMove: _move),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
