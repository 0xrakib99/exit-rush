import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../services/sound_service.dart';
import '../screens/splash_screen.dart';
import '../widgets/neon_button.dart';

class ExitRushApp extends StatelessWidget {
  const ExitRushApp({super.key, required this.app, required this.sound});
  final AppController app;
  final SoundService sound;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EXIT RUSH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kMint,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: kTealBgBottom,
        useMaterial3: true,
      ),
      home: SplashScreen(app: app, sound: sound),
    );
  }
}
