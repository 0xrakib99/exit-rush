import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../models/level_data.dart';
import '../services/sound_service.dart';
import 'app_controller.dart';
import 'game_session.dart';
import 'level_timer.dart';

/// GetX controller for one level attempt: wraps the pure
/// [GameSession], mirrors its state reactively, and plays
/// sounds / haptics. Animation and navigation stay in the screen.
class GameController extends GetxController {
  GameController({required this.spec, required this.app, required this.sound})
    : session = GameSession(spec) {
    timer.start();
  }

  final LevelSpec spec;
  final AppController app;
  final SoundService sound;
  final GameSession session;

  /// Bumped after every state change so Obx board/header rebuild.
  final revision = 0.obs;

  /// Elapsed level time; paused on pause/background, stopped on
  /// win/game over, reset on restart.
  final timer = LevelTimer();

  /// Whole elapsed seconds, refreshed by the screen's ticker so
  /// only the timer pill rebuilds once a second.
  final elapsedSeconds = 0.obs;

  void syncElapsed() {
    final seconds = timer.elapsed.inSeconds;
    if (seconds != elapsedSeconds.value) elapsedSeconds.value = seconds;
  }

  void pauseTimer() {
    timer.pause();
    syncElapsed();
  }

  void resumeTimer() => timer.resume();

  /// Stop the clock for good and return the final time.
  Duration stopTimer() {
    final result = timer.stop();
    syncElapsed();
    return result;
  }

  /// Arrow currently flying out (already removed from the model).
  final exitingArrow = Rxn<ArrowPath>();

  /// Arrow currently shaking after a blocked tap, -1 when none.
  final shakingId = (-1).obs;

  bool get isAnimating => exitingArrow.value != null || shakingId.value >= 0;

  void _feedback({bool alert = false}) {
    if (!app.vibration.value) return;
    if (alert) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  /// Tap the arrow occupying [cell]. Returns what happened so the
  /// screen can animate and navigate.
  TapResult tapCell(GridPos cell) {
    if (isAnimating) return TapResult.ignored;
    final arrow = session.arrowAt(cell);
    if (arrow == null) return TapResult.ignored;
    final result = session.tapArrow(arrow.id);
    switch (result) {
      case TapResult.cleared:
        exitingArrow.value = arrow;
        sound.play(GameSound.pop);
        _feedback();
      case TapResult.blocked:
        shakingId.value = arrow.id;
        sound.play(GameSound.blocked);
        _feedback(alert: true);
      case TapResult.ignored:
        break;
    }
    // The clock stops the moment the level is won or lost, so
    // the exit/shake animation time is not counted.
    if (session.status != GameStatus.playing) stopTimer();
    revision.value++;
    return result;
  }

  void finishExitAnimation() {
    exitingArrow.value = null;
    revision.value++;
  }

  void finishShakeAnimation() {
    shakingId.value = -1;
    revision.value++;
  }

  /// Highlight a free arrow. Returns false when no hints are left.
  bool useHint() {
    if (isAnimating) return false;
    final id = session.useHint();
    if (id == null) return false;
    sound.play(GameSound.tap);
    _feedback();
    revision.value++;
    return true;
  }

  void restart() {
    session.reset();
    timer.reset();
    elapsedSeconds.value = 0;
    exitingArrow.value = null;
    shakingId.value = -1;
    revision.value++;
  }
}
