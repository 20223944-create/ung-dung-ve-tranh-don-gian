import 'package:flutter/material.dart';

enum DrawingMode { pen, eraser, line, rectangle, circle }

enum BrushStyle { smooth, pencil, marker, airbrush }

extension DrawingModeX on DrawingMode {
  String get label {
    switch (this) {
      case DrawingMode.pen: return 'Bút vẽ';
      case DrawingMode.eraser: return 'Tẩy xóa';
      case DrawingMode.line: return 'Đường thẳng';
      case DrawingMode.rectangle: return 'Hình chữ nhật';
      case DrawingMode.circle: return 'Hình tròn';
    }
  }

  IconData get icon {
    switch (this) {
      case DrawingMode.pen: return Icons.gesture_rounded;
      case DrawingMode.eraser: return Icons.auto_fix_off_rounded;
      case DrawingMode.line: return Icons.horizontal_rule_rounded;
      case DrawingMode.rectangle: return Icons.crop_square_rounded;
      case DrawingMode.circle: return Icons.circle_outlined;
    }
  }
}
