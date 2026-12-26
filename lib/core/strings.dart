import '../models/level_data.dart';

/// All user-facing strings in English and Bangla.
class AppStrings {
  const AppStrings(this.bangla);
  final bool bangla;

  String get appName => 'EXIT RUSH';
  String get tagline => bangla
      ? 'তীরে ট্যাপ করো, বেলুন ফাটাও!'
      : 'Tap the arrows, pop the balloons!';
  String get play => bangla ? 'খেলো' : 'Play';
  String get levels => bangla ? 'লেভেল' : 'Levels';
  String get howToPlay => bangla ? 'কীভাবে খেলবে' : 'How to Play';
  String get settings => bangla ? 'সেটিংস' : 'Settings';
  String get sound => bangla ? 'শব্দ' : 'Sound';
  String get vibration => bangla ? 'ভাইব্রেশন' : 'Vibration';
  String get language => bangla ? 'ভাষা' : 'Language';
  String get english => 'English';
  String get banglaName => 'বাংলা';
  String get version => bangla ? 'সংস্করণ' : 'Version';
  String get resetProgress => bangla ? 'অগ্রগতি মুছে ফেলো' : 'Reset Progress';
  String get resetConfirmTitle => bangla ? 'অগ্রগতি মুছবে?' : 'Reset progress?';
  String get resetConfirmBody => bangla
      ? 'সব লেভেল আবার লক হয়ে যাবে এবং তারা মুছে যাবে।'
      : 'All levels will lock again and stars will be cleared.';
  String get cancel => bangla ? 'বাতিল' : 'Cancel';
  String get reset => bangla ? 'মুছে ফেলো' : 'Reset';
  String get level => bangla ? 'লেভেল' : 'Level';
  String get levelCaps => bangla ? 'লেভেল' : 'LEVEL';
  String get locked => bangla ? 'লক করা' : 'Locked';
  String get totalStars => bangla ? 'মোট তারা' : 'Total stars';
  String get pause => bangla ? 'বিরতি' : 'Pause';
  String get paused => bangla ? 'খেলা থেমে আছে' : 'Paused';
  String get resume => bangla ? 'চালিয়ে যাও' : 'Resume';
  String get restart => bangla ? 'আবার শুরু' : 'Restart';
  String get home => bangla ? 'হোম' : 'Home';
  String get next => bangla ? 'পরের লেভেল' : 'Next Level';
  String get replay => bangla ? 'আবার খেলো' : 'Replay';
  String get retry => bangla ? 'আবার চেষ্টা করো' : 'Retry';
  String get levelComplete => bangla ? 'লেভেল শেষ!' : 'Level Complete!';
  String get gameOver => bangla ? 'খেলা শেষ!' : 'Game Over!';
  String get gameOverBody => bangla
      ? 'সব হৃদয় শেষ। আবার চেষ্টা করো!'
      : 'Out of hearts. Try again!';
  String get balloons => bangla ? 'বেলুন' : 'Balloons';
  String get popBalloons => bangla ? 'বেলুন ফাটাও' : 'POP BALLOONS';
  String get crownBonus => bangla ? 'মুকুট বোনাস' : 'Crown bonus';
  String get hint => bangla ? 'ইঙ্গিত' : 'Hint';
  String get noHintsLeft => bangla ? 'ইঙ্গিত শেষ!' : 'No hints left!';
  String get blocked => bangla
      ? 'পথ বন্ধ! একটা হৃদয় গেল।'
      : 'Blocked! One heart lost.';
  String get allLevelsDone => bangla
      ? 'সব লেভেল শেষ! তুমি EXIT RUSH চ্যাম্পিয়ন!'
      : 'All levels complete! You are the EXIT RUSH champion!';

  String difficultyName(Difficulty difficulty) => switch (difficulty) {
        Difficulty.easy => bangla ? 'সহজ' : 'Easy',
        Difficulty.medium => bangla ? 'মাঝারি' : 'Medium',
        Difficulty.hard => bangla ? 'কঠিন' : 'Hard',
      };

  /// Streak pill text, like the reference "Amazing! 10 in a row!".
  String streakMessage(int streak) {
    if (streak >= 10) {
      return bangla ? 'অসাধারণ! টানা $streakটা!' : 'Amazing! $streak in a row!';
    }
    if (streak >= 5) {
      return bangla ? 'দারুণ! টানা $streakটা!' : 'Great! $streak in a row!';
    }
    if (streak >= 2) {
      return bangla ? 'টানা $streakটা তীর!' : '$streak arrows in a row!';
    }
    return bangla ? 'মুক্ত তীরে ট্যাপ করো!' : 'Tap a free arrow!';
  }

  List<String> get howToSteps => bangla
      ? const [
          'যেকোনো রঙিন তীর পথে ট্যাপ করো। তীরের মাথা যেদিকে, সেদিকেই সে উড়ে বেরিয়ে যাবে।',
          'বেরোনোর পথে অন্য তীর থাকলে সে আটকে যাবে আর একটা হৃদয় যাবে। ৩টা হৃদয়ই গেলে খেলা শেষ।',
          'প্রতিটা তীর বেরোলেই তার বেলুন ফাটবে। সব বেলুন ফাটালেই লেভেল শেষ!',
          'ভুল না করে টানা তীর বের করলে streak বাড়বে; টানা ৫টা হলেই +৩ মুকুট বোনাস!',
          'আটকে গেলে ইঙ্গিত (Hint) বোতাম চাপো — একটা মুক্ত তীর জ্বলে উঠবে। প্রতি লেভেলে ৩টা ইঙ্গিত।',
          'সহজ, মাঝারি আর কঠিন — মোট ৩৬টা লেভেল। লেভেল শেষ করলে পরেরটা খুলবে।',
        ]
      : const [
          'Tap any neon arrow path. It flies out in the direction its arrowhead points.',
          'If another arrow blocks the exit path, it stays stuck and you lose a heart. Lose all 3 hearts and the run ends.',
          'Every cleared arrow pops its balloon. Pop them all to finish the level!',
          'Clear arrows without a mistake to build a streak; 5 in a row earns the +3 crown bonus!',
          'Stuck? Tap Hint and a free arrow will glow. You get 3 hints per level.',
          '36 levels across Easy, Medium and Hard. Finishing a level unlocks the next one.',
        ];
}
