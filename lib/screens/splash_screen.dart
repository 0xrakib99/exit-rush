import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../services/sound_service.dart';
import '../widgets/balloon_cat.dart';
import '../widgets/neon_button.dart';
import 'home_screen.dart';

/// Splash: cat, balloons, title, then straight to Home.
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
      body: NeonBackground(
        child: Center(
          child: Obx(() {
            final s = widget.app.strings;
            widget.app.bangla.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    BalloonWidget(color: Color(0xFFFF3B6B), size: 44),
                    SizedBox(width: 6),
                    CatWidget(size: 120),
                    SizedBox(width: 6),
                    BalloonWidget(color: Color(0xFFFFD93B), size: 44),
                  ],
                ),
                const SizedBox(height: 20),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'EXIT RUSH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA7CFC2),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    backgroundColor: Color(0xFF13473C),
                    valueColor: AlwaysStoppedAnimation(kMint),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${s.version} v1.0.0+3',
                  style: const TextStyle(
                    color: Color(0xFF7FA396),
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
