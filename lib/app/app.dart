import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../services/sound_service.dart';
import '../screens/splash_screen.dart';
import '../widgets/app_ui.dart';

class ExitRushApp extends StatelessWidget {
  const ExitRushApp({super.key, required this.app, required this.sound});
  final AppController app;
  final SoundService sound;

  ThemeData _theme(AppPalette p, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
      ).copyWith(surface: p.surface, onSurface: p.text, primary: p.accent),
      scaffoldBackgroundColor: p.background,
      dialogTheme: DialogThemeData(backgroundColor: p.surface),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        title: 'EXIT RUSH',
        debugShowCheckedModeBanner: false,
        theme: _theme(AppPalette.light, Brightness.light),
        darkTheme: _theme(AppPalette.dark, Brightness.dark),
        themeMode: app.darkTheme.value ? ThemeMode.dark : ThemeMode.light,
        home: SplashScreen(app: app, sound: sound),
    );
  }
}
