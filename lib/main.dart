import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'controllers/app_controller.dart';
import 'services/sound_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<dynamic>('exit_rush');
  final app = Get.put(AppController(box));
  final sound = SoundService(
    enabled: () => app.sound.value,
    volume: () => app.soundVolume.value,
  );
  runApp(ExitRushApp(app: app, sound: sound));
}
