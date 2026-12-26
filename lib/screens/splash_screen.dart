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
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Obx(() {
            final s = widget.app.strings;
            widget.app.bangla.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_forward, color: p.accent, size: 44),
                const SizedBox(height: 20),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'EXIT RUSH',
                    style: TextStyle(
                      color: p.text,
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
                  style: TextStyle(
                    color: p.muted,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: p.progressTrack,
                    valueColor: AlwaysStoppedAnimation(p.accent),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${s.version} v1.0.0+10',
                  style: TextStyle(
                    color: p.faint,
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
