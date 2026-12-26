import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import '../screens/home_screen.dart';

class ExitRushApp extends StatelessWidget {
  const ExitRushApp({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EXIT RUSH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5A0),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF070B1E),
        useMaterial3: true,
      ),
      home: HomeScreen(controller: controller),
    );
  }
}
