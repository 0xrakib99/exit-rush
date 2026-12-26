import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

import '../core/strings.dart';
import '../models/level_data.dart';

/// Settings (theme / language / sound / vibration / gameplay) and
/// progression (unlocked level, stars, best times), persisted in a
/// Hive box. GetX reactive state.
class AppController extends GetxController {
  AppController(this._box) {
    darkTheme.value = _box.get(_kDarkTheme, defaultValue: true) as bool;
    sound.value = _box.get(_kSound, defaultValue: true) as bool;
    soundVolume.value = (_box.get(_kSoundVolume, defaultValue: 1.0) as num)
        .toDouble();
    vibration.value = _box.get(_kVibration, defaultValue: true) as bool;
    bangla.value = _box.get(_kBangla, defaultValue: false) as bool;
    showTimer.value = _box.get(_kShowTimer, defaultValue: true) as bool;
    confirmRestart.value =
        _box.get(_kConfirmRestart, defaultValue: false) as bool;
    unlockedLevel.value = _box.get(_kUnlocked, defaultValue: 1) as int;
    final rawStars = _box.get(_kStars, defaultValue: const {}) as Map;
    stars.assignAll(
      rawStars.map((k, v) => MapEntry(int.parse(k.toString()), v as int)),
    );
    coins.value = _box.get(_kCoins, defaultValue: 0) as int;
    _lastDailyClaim = _box.get(_kLastDailyClaim) as String?;
    _dailyStreak = _box.get(_kDailyStreak, defaultValue: 0) as int;
    final rawBest = _box.get(_kBestTimes, defaultValue: const {}) as Map;
    bestTimesMs.assignAll(
      rawBest.map((k, v) => MapEntry(int.parse(k.toString()), v as int)),
    );
  }

  final Box<dynamic> _box;

  static const _kDarkTheme = 'dark_theme';
  static const _kSound = 'sound';
  static const _kSoundVolume = 'sound_volume';
  static const _kShowTimer = 'show_timer';
  static const _kConfirmRestart = 'confirm_restart';
  static const _kVibration = 'vibration';
  static const _kBangla = 'bangla';
  static const _kUnlocked = 'unlocked_level';
  static const _kStars = 'stars';
  static const _kBestTimes = 'best_times_ms';
  static const _kCoins = 'coins';
  static const _kLastDailyClaim = 'last_daily_claim';
  static const _kDailyStreak = 'daily_streak';

  /// True = Dark theme, false = Light theme.
  final darkTheme = true.obs;
  final sound = true.obs;

  /// Sound-effect volume, 0.0–1.0.
  final soundVolume = 1.0.obs;
  final vibration = true.obs;
  final bangla = false.obs;

  /// Show the mm:ss timer pill during a level (best time is still
  /// recorded when hidden).
  final showTimer = true.obs;

  /// Ask before restarting a level from the header button.
  final confirmRestart = false.obs;

  /// Highest level number the player may open (1-based).
  final unlockedLevel = 1.obs;
  final stars = <int, int>{}.obs;

  /// Fastest completion time per level, in milliseconds.
  final bestTimesMs = <int, int>{}.obs;

  /// Coin balance (level-complete + daily rewards).
  final coins = 0.obs;
  String? _lastDailyClaim;
  int _dailyStreak = 0;

  /// 7-day daily reward cycle amounts.
  static const dailyRewardAmounts = [50, 60, 70, 80, 90, 100, 150];

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool dailyRewardAvailable({DateTime? now}) =>
      _lastDailyClaim != _dateKey(now ?? DateTime.now());

  /// Streak day (1–7) the next claim will pay.
  int nextDailyRewardDay({DateTime? now}) {
    final today = now ?? DateTime.now();
    if (!dailyRewardAvailable(now: today)) return _dailyStreak;
    final yesterday = _dateKey(today.subtract(const Duration(days: 1)));
    if (_lastDailyClaim == yesterday) return _dailyStreak % 7 + 1;
    return 1;
  }

  int nextDailyRewardAmount({DateTime? now}) =>
      dailyRewardAmounts[nextDailyRewardDay(now: now) - 1];

  /// Claim today's reward. Returns coins paid (0 if already claimed).
  Future<int> claimDailyReward({DateTime? now}) async {
    final today = now ?? DateTime.now();
    if (!dailyRewardAvailable(now: today)) return 0;
    final day = nextDailyRewardDay(now: today);
    final amount = dailyRewardAmounts[day - 1];
    _dailyStreak = day;
    _lastDailyClaim = _dateKey(today);
    coins.value += amount;
    await _box.put(_kCoins, coins.value);
    await _box.put(_kLastDailyClaim, _lastDailyClaim);
    await _box.put(_kDailyStreak, _dailyStreak);
    return amount;
  }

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

  Future<void> setDarkTheme(bool value) async {
    darkTheme.value = value;
    // GetMaterialApp caches its initial themeMode, so switch live
    // through GetX when the app is mounted.
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    await _box.put(_kDarkTheme, value);
  }

  Future<void> setSound(bool value) async {
    sound.value = value;
    await _box.put(_kSound, value);
  }

  Future<void> setSoundVolume(double value) async {
    soundVolume.value = value.clamp(0.0, 1.0);
    await _box.put(_kSoundVolume, soundVolume.value);
  }

  Future<void> setVibration(bool value) async {
    vibration.value = value;
    await _box.put(_kVibration, value);
  }

  Future<void> setBangla(bool value) async {
    bangla.value = value;
    await _box.put(_kBangla, value);
  }

  Future<void> setShowTimer(bool value) async {
    showTimer.value = value;
    await _box.put(_kShowTimer, value);
  }

  Future<void> setConfirmRestart(bool value) async {
    confirmRestart.value = value;
    await _box.put(_kConfirmRestart, value);
  }

  /// Levels finished at least once (stars recorded).
  int get completedLevels => stars.values.where((v) => v > 0).length;

  /// Record a win: keep the best stars and best (fastest) time,
  /// and unlock the next level. [elapsedMs] is the completion time.
  Future<WinResult> recordWin({
    required int levelNumber,
    required int earnedStars,
    int? elapsedMs,
    int crownBonus = 0,
  }) async {
    final firstClear = (stars[levelNumber] ?? 0) == 0;
    final difficulty = kLevels[levelNumber - 1].difficulty;
    final base = switch (difficulty) {
      Difficulty.easy => 20,
      Difficulty.medium => 30,
      Difficulty.hard => 40,
    };
    final fullCoins = base + earnedStars * 10 + crownBonus * 5;
    final coinsEarned = firstClear ? fullCoins : (fullCoins / 4).ceil();
    coins.value += coinsEarned;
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
    await _box.put(_kCoins, coins.value);
    return WinResult(
      finishedAll: levelNumber >= kLevels.length,
      isNewBest: isNewBest,
      bestTimeMs: bestTimesMs[levelNumber],
      coinsEarned: coinsEarned,
      coinBalance: coins.value,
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
    this.coinsEarned = 0,
    this.coinBalance = 0,
  });

  /// True when the final level was finished.
  final bool finishedAll;

  /// True when this run set a new fastest time for the level.
  final bool isNewBest;

  /// Best time for the level after this win, if one is recorded.
  final int? bestTimeMs;

  /// Coins paid for this win and the new balance.
  final int coinsEarned;
  final int coinBalance;
}
