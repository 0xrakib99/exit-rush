import 'package:flutter/material.dart';

import '../controllers/game_session.dart';
import '../models/level_data.dart';

class MazeBoard extends StatelessWidget {
  const MazeBoard({super.key, required this.session});
  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final level = session.level;
    return AspectRatio(
      aspectRatio: level.width / level.height,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1128),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF00C2FF), width: 1.4),
          boxShadow: const [
            BoxShadow(color: Color(0x3300C2FF), blurRadius: 18),
          ],
        ),
        child: Column(
          children: [
            for (var y = 0; y < level.height; y++)
              Expanded(
                child: Row(
                  children: [
                    for (var x = 0; x < level.width; x++)
                      Expanded(child: _cell(GridPos(x, y))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(GridPos pos) {
    final level = session.level;
    final ch = level.cellAt(pos);
    if (ch == '#') {
      return Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: const Color(0xFF243B7A),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFF3556B8), width: 0.6),
        ),
      );
    }

    Widget? content;
    if (pos == session.player) {
      content = const FittedBox(
        child: Icon(Icons.directions_run, color: Color(0xFF00E5FF)),
      );
    } else if (session.enemies.any((e) => e.pos == pos)) {
      content = const FittedBox(
        child: Icon(Icons.coronavirus, color: Color(0xFFFF4D6D)),
      );
    } else if (ch == 'E') {
      final locked = level.requiresKey && !session.hasKey;
      content = FittedBox(
        child: Icon(
          locked ? Icons.lock : Icons.meeting_room,
          color: locked ? const Color(0xFFFFB300) : const Color(0xFF00E5A0),
        ),
      );
    } else if (ch == 'K' && !session.hasKey) {
      content = const FittedBox(
        child: Icon(Icons.key, color: Color(0xFFFFD54F)),
      );
    } else if (ch == 'C' && !session.collectedCoins.contains(pos)) {
      content = const FittedBox(
        child: Icon(Icons.monetization_on, color: Color(0xFFFFCA28)),
      );
    }

    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: ch == 'E' ? const Color(0xFF0B3D2E) : const Color(0xFF111C3D),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(2),
      child: content,
    );
  }
}
