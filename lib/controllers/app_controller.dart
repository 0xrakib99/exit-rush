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
  }

  final Box<dynamic> _box;

  static const _kSound = 'sound';
  static const _kVibration = 'vibration';
  static const _kBangla = 'bangla';
  static const _kUnlocked = 'unlocked_level';
  static const _kStars = 'stars';

  final sound = true.obs;
  final vibration = true.obs;
  final bangla = false.obs;

  /// Highest level number the player may open (1-based).
  final unlockedLevel = 1.obs;
  final stars = <int, int>{}.obs;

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

  /// Record a win: keep the best stars and unlock the next level.
  /// Returns true when this win finished the final level.
  Future<bool> recordWin({
    required int levelNumber,
    required int earnedStars,
  }) async {
    if (earnedStars > (stars[levelNumber] ?? 0)) {
      stars[levelNumber] = earnedStars;
    }
    if (levelNumber >= unlockedLevel.value && levelNumber < kLevels.length) {
      unlockedLevel.value = levelNumber + 1;
    }
    await _box.put(_kUnlocked, unlockedLevel.value);
    await _box.put(
      _kStars,
      stars.map((k, v) => MapEntry(k.toString(), v)),
    );
    return levelNumber >= kLevels.length;
  }

  Future<void> resetProgress() async {
    unlockedLevel.value = 1;
    stars.clear();
    await _box.put(_kUnlocked, 1);
    await _box.delete(_kStars);
  }
}
