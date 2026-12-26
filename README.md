# EXIT RUSH

A fast escape maze game built with Flutter. Beat the timer, grab the key,
dodge the enemies, and escape through the green door.

> Note: this project was built from the game concept because the repository
> was empty and no agenda/spec file was present in it.

## Features

- 12 hand-designed maze levels with increasing size, keys, coins and enemies
- Swipe controls plus an on-screen D-pad
- Countdown timer, moves counter, 3 lives, pause / resume / restart
- Locked exit doors that need a golden key on some levels
- Moving enemies — getting caught costs a life and respawns you at the start
- Stars per level (escape + all coins + fast finish) and best times
- Level lock/unlock progression, saved on the device
- Bangla + English UI, switchable in Settings
- Sound (system sounds) and vibration toggles, saved on the device
- Dark neon UI, responsive on narrow and short screens
- No demo data, no dead buttons: every control works

## How to play

1. Swipe, or tap the arrow buttons, to move the player.
2. Escape through the green door before the timer runs out.
3. On some levels the door is locked — grab the golden key first.
4. Collect coins and finish fast to earn more stars (up to 3 per level).
5. Avoid the red enemies. Getting caught costs one life; lose all 3 and the
   run ends.
6. Finishing a level unlocks the next one.

## Tech

- Flutter, plain `StatefulWidget` + `ChangeNotifier` (no state-management
  package), one dependency: `shared_preferences` for settings/progression.
- Clean folders: `lib/app`, `lib/core`, `lib/models`, `lib/controllers`,
  `lib/screens`, `lib/widgets`. Game rules live in a pure-Dart
  `GameSession` so they are fully unit-tested.
- Application ID: `com.rakib.exit_rush`, version `1.0.0+1`.

## Run

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Android Studio folder on the build PC:
`C:\Users\jihan\StudioProjects\exit_rush`

Note: launcher icon PNGs are binary files and are not carried by the
GitHub snapshot push, so a fresh clone shows the default Flutter icon
until the icons are regenerated; the shipped APK has the custom icon.
