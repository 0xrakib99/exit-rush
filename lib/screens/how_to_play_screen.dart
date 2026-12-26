import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../widgets/app_ui.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key, required this.app});
  final AppController app;

  static const _icons = [
    Icons.touch_app,
    Icons.favorite,
    Icons.circle_outlined,
    Icons.local_fire_department,
    Icons.lightbulb_outline,
    Icons.grid_view,
    Icons.timer_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final p = paletteOf(context);
    return Scaffold(
      body: AppBackground(
        child: Obx(() {
          final s = app.strings;
          app.bangla.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: p.text),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        s.howToPlay,
                        style: TextStyle(
                          color: p.text,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: s.howToSteps.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(_icons[index], color: p.accent),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s.howToSteps[index],
                              style: TextStyle(
                                color: p.text,
                                fontSize: 15,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
