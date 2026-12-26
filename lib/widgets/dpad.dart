import 'package:flutter/material.dart';

import '../models/level_data.dart';

class DPad extends StatelessWidget {
  const DPad({super.key, required this.onMove});
  final void Function(GridPos direction) onMove;

  Widget _button(IconData icon, GridPos dir, String label) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: const Color(0xFF16213E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF00C2FF), width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onMove(dir),
          child: SizedBox(
            width: 62,
            height: 62,
            child: Icon(icon, color: const Color(0xFF00C2FF), size: 32),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(Icons.keyboard_arrow_up, const GridPos(0, -1), 'Up'),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(Icons.keyboard_arrow_left, const GridPos(-1, 0), 'Left'),
            const SizedBox(width: 74),
            _button(Icons.keyboard_arrow_right, const GridPos(1, 0), 'Right'),
          ],
        ),
        const SizedBox(height: 6),
        _button(Icons.keyboard_arrow_down, const GridPos(0, 1), 'Down'),
      ],
    );
  }
}
