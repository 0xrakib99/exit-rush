import '../models/level_data.dart';

/// All user-facing strings in English and Bangla.
class AppStrings {
  const AppStrings(this.bangla);
  final bool bangla;

  String get appName => 'EXIT RUSH';
  String get tagline => bangla
      ? 'পথ খুঁজে বের করো, বেরিয়ে যাও।'
      : 'Find the path. Rush to exit.';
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
  String get appearance => bangla ? 'থিম' : 'Appearance';
  String get dark => bangla ? 'ডার্ক' : 'Dark';
  String get light => bangla ? 'লাইট' : 'Light';
  String get soundEffects => bangla ? 'শব্দ' : 'Sound effects';
  String get soundVolume => bangla ? 'শব্দের মাত্রা' : 'Sound volume';
  String get gameplay => bangla ? 'গেমপ্লে' : 'Gameplay';
  String get showTimer => bangla ? 'সময় দেখাও' : 'Show timer';
  String get showTimerHint =>
      bangla ? 'খেলার সময় উপরে ঘড়ি দেখাবে' : 'Show the clock while playing';
  String get confirmRestart =>
      bangla ? 'আবার শুরুর আগে জিজ্ঞেস করো' : 'Confirm before restart';
  String get confirmRestartHint => bangla
      ? 'ভুলে চাপ পড়লে লেভেল হারাবে না'
      : 'Avoid losing a level by an accidental tap';
  String get restartConfirmTitle =>
      bangla ? 'লেভেল আবার শুরু করবে?' : 'Restart this level?';
  String get restartConfirmBody => bangla
      ? 'এই চেষ্টার অগ্রগতি মুছে যাবে।'
      : 'Progress in this attempt will be lost.';
  String get helpAndAbout => bangla ? 'সাহায্য ও তথ্য' : 'Help & about';
  String get zoom => bangla ? 'জুম' : 'Zoom';
  String get coins => bangla ? 'কয়েন' : 'Coins';
  String get coinsEarned => bangla ? 'কয়েন পেয়েছো' : 'Coins earned';
  String get dailyReward => bangla ? 'দৈনিক পুরস্কার' : 'Daily Reward';
  String get claim => bangla ? 'নাও' : 'Claim';
  String get claimedToday =>
      bangla ? 'আজকের পুরস্কার নেওয়া হয়েছে' : 'Claimed today';
  String dailyRewardBody(int amount, int day) => bangla
      ? 'দিন $day: $amount কয়েন পাবে। প্রতিদিন এসে আরো নাও!'
      : 'Day $day: you get $amount coins. Come back daily for more!';
  String dailyClaimedBody(int amount) =>
      bangla ? '$amount কয়েন যোগ হয়েছে!' : '$amount coins added!';
  String get gridDots => bangla ? 'ডট গ্রিড' : 'Dot grid';
  String get progress => bangla ? 'অগ্রগতি' : 'Progress';
  String get completed => bangla ? 'শেষ করা লেভেল' : 'Completed levels';
  String get unlocked => bangla ? 'খোলা লেভেল' : 'Unlocked up to';
  String get aboutBody => bangla
      ? 'EXIT RUSH — তীরের জট থেকে পথ বের করো। ৩০০টা লেভেল, প্রতিটায় ৫০+ তীর।'
      : 'EXIT RUSH — find the path out of the arrow maze. 300 levels, 50+ arrows each.';
  String get resetProgress => bangla ? 'অগ্রগতি মুছে ফেলো' : 'Reset Progress';
  String get resetConfirmTitle => bangla ? 'অগ্রগতি মুছবে?' : 'Reset progress?';
  String get resetConfirmBody => bangla
      ? 'সব লেভেল আবার লক হয়ে যাবে, তারা আর সেরা সময় মুছে যাবে।'
      : 'All levels will lock again; stars and best times will be cleared.';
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
  String get gameOverBody =>
      bangla ? 'সব হৃদয় শেষ। আবার চেষ্টা করো!' : 'Out of hearts. Try again!';
  String get arrows => bangla ? 'তীর' : 'Arrows';
  String get clearArrows => bangla ? 'তীর বের করো' : 'Clear arrows';
  String get crownBonus => bangla ? 'মুকুট বোনাস' : 'Crown bonus';
  String get time => bangla ? 'সময়' : 'Time';
  String get bestTime => bangla ? 'সেরা সময়' : 'Best time';
  String get newBestTime => bangla ? 'নতুন সেরা সময়!' : 'New best time!';
  String get hint => bangla ? 'ইঙ্গিত' : 'Hint';
  String get noHintsLeft => bangla ? 'ইঙ্গিত শেষ!' : 'No hints left!';
  String get blocked =>
      bangla ? 'পথ বন্ধ! একটা হৃদয় গেল।' : 'Blocked! One heart lost.';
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
          'সব তীর বের করলেই লেভেল শেষ।',
          'ভুল না করে টানা তীর বের করলে streak বাড়বে; টানা ৫টা হলেই +৩ মুকুট বোনাস!',
          'আটকে গেলে ইঙ্গিত (Hint) বোতাম চাপো — একটা মুক্ত তীর দেখিয়ে দেবে। প্রতি লেভেলে ৩টা ইঙ্গিত।',
          'সহজ, মাঝারি আর কঠিন — প্রতিটায় ১০০টা করে মোট ৩০০টা লেভেল। লেভেল শেষ করলে পরেরটা খুলবে।',
          'খেলার সময় উপরে ঘড়ি চলবে। প্রতিটা লেভেলের সেরা সময় সেভ থাকে — নিজের রেকর্ড ভাঙার চেষ্টা করো!',
        ]
      : const [
          'Tap an arrow. It moves out in the direction its arrowhead points.',
          'If another arrow blocks the exit path, it stays stuck and you lose a heart. Lose all 3 hearts and the run ends.',
          'Clear every arrow to finish the level.',
          'Clear arrows without a mistake to build a streak; 5 in a row earns the +3 crown bonus!',
          'Stuck? Tap Hint and a free arrow will be marked. You get 3 hints per level.',
          '300 levels: 100 Easy, 100 Medium and 100 Hard. Finishing a level unlocks the next one.',
          'A timer runs while you play. Your best time for each level is saved — try to beat your own record!',
        ];
}
