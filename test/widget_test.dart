import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ung_dung_ve_tranh_don_gian/models/canvas_point.dart';

void main() {
  test('CanvasPoint giu ti le khi doi kich thuoc canvas', () {
    final point = CanvasPoint.fromOffset(
      const Offset(25, 40),
      const Size(100, 80),
    );

    expect(
      point.toOffset(const Size(200, 160)),
      const Offset(50, 80),
    );
  });
}
