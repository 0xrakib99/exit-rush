import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../widgets/neon_button.dart';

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
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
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
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        s.howToPlay,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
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
                        color: kPillFill,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kMintDim),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(_icons[index], color: kMint),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              s.howToSteps[index],
                              style: const TextStyle(
                                color: Colors.white,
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
