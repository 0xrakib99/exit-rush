/// All user-facing strings in English and Bangla.
class AppStrings {
  const AppStrings(this.bangla);
  final bool bangla;

  String get appName => 'EXIT RUSH';
  String get tagline =>
      bangla ? 'সময় শেষ হওয়ার আগেই পালাও!' : 'Escape before time runs out!';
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
      ? 'সব লেভেল আবার লক হয়ে যাবে এবং তারা ও সেরা সময় মুছে যাবে।'
      : 'All levels will lock again and stars and best times will be cleared.';
  String get cancel => bangla ? 'বাতিল' : 'Cancel';
  String get reset => bangla ? 'মুছে ফেলো' : 'Reset';
  String get level => bangla ? 'লেভেল' : 'Level';
  String get locked => bangla ? 'লক করা' : 'Locked';
  String get bestTime => bangla ? 'সেরা সময়' : 'Best time';
  String get totalStars => bangla ? 'মোট তারা' : 'Total stars';
  String get pause => bangla ? 'বিরতি' : 'Pause';
  String get resume => bangla ? 'চালিয়ে যাও' : 'Resume';
  String get restart => bangla ? 'আবার শুরু' : 'Restart';
  String get home => bangla ? 'হোম' : 'Home';
  String get next => bangla ? 'পরের লেভেল' : 'Next Level';
  String get replay => bangla ? 'আবার খেলো' : 'Replay';
  String get retry => bangla ? 'আবার চেষ্টা করো' : 'Retry';
  String get youEscaped => bangla ? 'পালাতে পেরেছো!' : 'You Escaped!';
  String get youLost => bangla ? 'ধরা পড়ে গেছো!' : 'Caught!';
  String get timeUp => bangla ? 'সময় শেষ!' : 'Time Up!';
  String get time => bangla ? 'সময়' : 'Time';
  String get moves => bangla ? 'চাল' : 'Moves';
  String get coins => bangla ? 'কয়েন' : 'Coins';
  String get lives => bangla ? 'জীবন' : 'Lives';
  String get keyNeeded => bangla
      ? 'দরজা লক করা! আগে চাবি খুঁজে নাও।'
      : 'The door is locked! Find the key first.';
  String get keyFound => bangla ? 'চাবি পেয়েছো!' : 'Key found!';
  String get caughtByEnemy => bangla
      ? 'শত্রু ধরেছে! একটা জীবন গেল।'
      : 'An enemy caught you! One life lost.';
  String get allLevelsDone => bangla
      ? 'সব লেভেল শেষ! তুমি EXIT RUSH চ্যাম্পিয়ন!'
      : 'All levels complete! You are the EXIT RUSH champion!';

  List<String> get howToSteps => bangla
      ? const [
          'সোয়াইপ করো অথবা নিচের তীর বোতাম চেপে খেলোয়াড়কে চালাও।',
          'সময় শেষ হওয়ার আগে সবুজ দরজা দিয়ে পালাও।',
          'কিছু লেভেলে দরজা লক করা থাকে — আগে সোনালি চাবি নিতে হবে।',
          'কয়েন সংগ্রহ করো, দ্রুত শেষ করো — বেশি তারা পাবে।',
          'লাল শত্রুদের থেকে দূরে থাকো। ধরলে একটা জীবন যাবে; ৩টা জীবনই গেলে খেলা শেষ।',
          'লেভেল শেষ করলে পরের লেভেল খুলে যাবে।',
        ]
      : const [
          'Swipe, or tap the arrow buttons, to move the player.',
          'Escape through the green door before the timer runs out.',
          'On some levels the door is locked — grab the golden key first.',
          'Collect coins and finish fast to earn more stars.',
          'Avoid the red enemies. Getting caught costs one life; lose all 3 and the run ends.',
          'Finishing a level unlocks the next one.',
        ];
}
