import 'package:flutter/material.dart';

class CanvasPoint {
  const CanvasPoint({
    required this.x,
    required this.y,
  });

  final double x;
  final double y;

  factory CanvasPoint.fromOffset(Offset offset, Size canvasSize) {
    final width = canvasSize.width <= 0 ? 1.0 : canvasSize.width;
    final height = canvasSize.height <= 0 ? 1.0 : canvasSize.height;

    return CanvasPoint(
      x: (offset.dx / width).clamp(0.0, 1.0),
      y: (offset.dy / height).clamp(0.0, 1.0),
    );
  }

  factory CanvasPoint.fromMap(Map<String, dynamic> map) {
    return CanvasPoint(
      x: (map['x'] as num?)?.toDouble() ?? 0,
      y: (map['y'] as num?)?.toDouble() ?? 0,
    );
  }

  Offset toOffset(Size canvasSize) {
    return Offset(x * canvasSize.width, y * canvasSize.height);
  }

  Map<String, dynamic> toMap() {
    return {
      'x': x,
      'y': y,
    };
  }
}
