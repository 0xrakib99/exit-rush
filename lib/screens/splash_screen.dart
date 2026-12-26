import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../services/sound_service.dart';
import '../widgets/app_ui.dart';
import 'home_screen.dart';

/// Splash: title, then straight to Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.app, required this.sound});
  final AppController app;
  final SoundService sound;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(app: widget.app, sound: widget.sound),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Obx(() {
            final s = widget.app.strings;
            widget.app.bangla.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_forward, color: kAccent, size: 44),
                const SizedBox(height: 20),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'EXIT RUSH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA8ADB3),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Color(0xFF2B3035),
                    valueColor: AlwaysStoppedAnimation(kAccent),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${s.version} v1.0.0+5',
                  style: const TextStyle(
                    color: Color(0xFF9AA0A6),
                    fontSize: 13,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
