import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';
import '../models/level_data.dart';

/// Settings (sound / vibration / language) and progression
/// (unlocked level, stars, best times), persisted with shared_preferences.
class AppController extends ChangeNotifier {
  AppController(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  static const _kSound = 'sound';
  static const _kVibration = 'vibration';
  static const _kBangla = 'bangla';
  static const _kUnlocked = 'unlocked_level';
  static const _kStars = 'stars';
  static const _kBestTimes = 'best_times';

  bool sound = true;
  bool vibration = true;
  bool bangla = false;

  /// Highest level number the player may open (1-based).
  int unlockedLevel = 1;
  final Map<int, int> stars = {};
  final Map<int, int> bestTimes = {};

  AppStrings get strings => AppStrings(bangla);
  int get totalStars => stars.values.fold(0, (a, b) => a + b);
  bool isUnlocked(int levelNumber) => levelNumber <= unlockedLevel;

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

  void _load() {
    sound = _prefs.getBool(_kSound) ?? true;
    vibration = _prefs.getBool(_kVibration) ?? true;
    bangla = _prefs.getBool(_kBangla) ?? false;
    unlockedLevel = _prefs.getInt(_kUnlocked) ?? 1;
    stars.addAll(_decodeIntMap(_prefs.getString(_kStars)));
    bestTimes.addAll(_decodeIntMap(_prefs.getString(_kBestTimes)));
  }

  Map<int, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(int.parse(k), (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  String _encodeIntMap(Map<int, int> map) =>
      jsonEncode(map.map((k, v) => MapEntry(k.toString(), v)));

  Future<void> setSound(bool value) async {
    sound = value;
    notifyListeners();
    await _prefs.setBool(_kSound, value);
  }

  Future<void> setVibration(bool value) async {
    vibration = value;
    notifyListeners();
    await _prefs.setBool(_kVibration, value);
  }

  Future<void> setBangla(bool value) async {
    bangla = value;
    notifyListeners();
    await _prefs.setBool(_kBangla, value);
  }

  /// Record a win: keep the best stars / fastest time and unlock the next
  /// level. Returns true when this win finished the final level.
  Future<bool> recordWin({
    required int levelNumber,
    required int earnedStars,
    required int elapsedSeconds,
  }) async {
    if (earnedStars > (stars[levelNumber] ?? 0)) {
      stars[levelNumber] = earnedStars;
    }
    final previousBest = bestTimes[levelNumber];
    if (previousBest == null || elapsedSeconds < previousBest) {
      bestTimes[levelNumber] = elapsedSeconds;
    }
    if (levelNumber >= unlockedLevel && levelNumber < kLevels.length) {
      unlockedLevel = levelNumber + 1;
    }
    notifyListeners();
    await _prefs.setInt(_kUnlocked, unlockedLevel);
    await _prefs.setString(_kStars, _encodeIntMap(stars));
    await _prefs.setString(_kBestTimes, _encodeIntMap(bestTimes));
    return levelNumber >= kLevels.length;
  }

  Future<void> resetProgress() async {
    unlockedLevel = 1;
    stars.clear();
    bestTimes.clear();
    notifyListeners();
    await _prefs.setInt(_kUnlocked, 1);
    await _prefs.remove(_kStars);
    await _prefs.remove(_kBestTimes);
  }
}
