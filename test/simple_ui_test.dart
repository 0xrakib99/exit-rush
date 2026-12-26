import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v5 UI stays plain: no glow, gradient, balloon or cat widgets', () {
    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    for (final banned in [
      'Gradient',
      'BoxShadow',
      'MaskFilter',
      'CatWidget',
      'paintBalloon',
      'paintCat',
      'balloon_cat',
    ]) {
      expect(source, isNot(contains(banned)), reason: banned);
    }
    expect(File('lib/widgets/balloon_cat.dart').existsSync(), isFalse);
    // v10: arrows drawn at 0.19 of a cell (fuller than v9's
    // 0.16, still thinner than v5's 0.22).
    expect(source, contains('cell * 0.19'));
    expect(source, isNot(contains('strokeWidth = cell * 0.22')));
  });
}
