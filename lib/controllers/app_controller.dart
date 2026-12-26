import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../core/strings.dart';
import '../models/level_data.dart';

/// Settings (sound / vibration / language) and progression (unlocked
/// level, stars), persisted in a Hive box. GetX reactive state.
class AppController extends GetxController {
  AppController(this._box) {
    sound.value = _box.get(_kSound, defaultValue: true) as bool;
    vibration.value = _box.get(_kVibration, defaultValue: true) as bool;
    bangla.value = _box.get(_kBangla, defaultValue: false) as bool;
    unlockedLevel.value = _box.get(_kUnlocked, defaultValue: 1) as int;
    final rawStars = _box.get(_kStars, defaultValue: const {}) as Map;
    stars.assignAll(
      rawStars.map((k, v) => MapEntry(int.parse(k.toString()), v as int)),
    );
    final rawBest = _box.get(_kBestTimes, defaultValue: const {}) as Map;
    bestTimesMs.assignAll(
      rawBest.map((k, v) => MapEntry(int.parse(k.toString()), v as int)),
    );
  }

  final Box<dynamic> _box;

  static const _kSound = 'sound';
  static const _kVibration = 'vibration';
  static const _kBangla = 'bangla';
  static const _kUnlocked = 'unlocked_level';
  static const _kStars = 'stars';
  static const _kBestTimes = 'best_times_ms';

  final sound = true.obs;
  final vibration = true.obs;
  final bangla = false.obs;

  /// Highest level number the player may open (1-based).
  final unlockedLevel = 1.obs;
  final stars = <int, int>{}.obs;

  /// Fastest completion time per level, in milliseconds.
  final bestTimesMs = <int, int>{}.obs;

  int? bestTimeMs(int levelNumber) => bestTimesMs[levelNumber];

  AppStrings get strings => AppStrings(bangla.value);
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  bool isUnlocked(int levelNumber) => levelNumber <= unlockedLevel.value;

  /// First unlocked level that has not been finished yet,
  /// or the last level when everything is done.
  int get nextPlayLevel {
    for (final level in kLevels) {
      if (isUnlocked(level.number) && (stars[level.number] ?? 0) == 0) {
        return level.number;
      }
    }
    return kLevels.last.number;
  }

  Future<void> setSound(bool value) async {
    sound.value = value;
    await _box.put(_kSound, value);
  }

  Future<void> setVibration(bool value) async {
    vibration.value = value;
    await _box.put(_kVibration, value);
  }

  Future<void> setBangla(bool value) async {
    bangla.value = value;
    await _box.put(_kBangla, value);
  }

  /// Record a win: keep the best stars and best (fastest) time,
  /// and unlock the next level. [elapsedMs] is the completion time.
  Future<WinResult> recordWin({
    required int levelNumber,
    required int earnedStars,
    int? elapsedMs,
  }) async {
    if (earnedStars > (stars[levelNumber] ?? 0)) {
      stars[levelNumber] = earnedStars;
    }
    var isNewBest = false;
    if (elapsedMs != null && elapsedMs >= 0) {
      final previous = bestTimesMs[levelNumber];
      if (previous == null || elapsedMs < previous) {
        bestTimesMs[levelNumber] = elapsedMs;
        isNewBest = true;
      }
    }
    if (levelNumber >= unlockedLevel.value && levelNumber < kLevels.length) {
      unlockedLevel.value = levelNumber + 1;
    }
    await _box.put(_kUnlocked, unlockedLevel.value);
    await _box.put(_kStars, stars.map((k, v) => MapEntry(k.toString(), v)));
    await _box.put(
      _kBestTimes,
      bestTimesMs.map((k, v) => MapEntry(k.toString(), v)),
    );
    return WinResult(
      finishedAll: levelNumber >= kLevels.length,
      isNewBest: isNewBest,
      bestTimeMs: bestTimesMs[levelNumber],
    );
  }

  Future<void> resetProgress() async {
    unlockedLevel.value = 1;
    stars.clear();
    bestTimesMs.clear();
    await _box.put(_kUnlocked, 1);
    await _box.delete(_kStars);
    await _box.delete(_kBestTimes);
  }
}

/// Outcome of recording a win, for the level-complete screen.
class WinResult {
  const WinResult({
    required this.finishedAll,
    required this.isNewBest,
    required this.bestTimeMs,
  });

  /// True when the final level was finished.
  final bool finishedAll;

  /// True when this run set a new fastest time for the level.
  final bool isNewBest;

  /// Best time for the level after this win, if one is recorded.
  final int? bestTimeMs;
}
