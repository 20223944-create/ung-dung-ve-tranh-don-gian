import 'package:flutter/material.dart';

import 'canvas_point.dart';
import 'drawing_mode.dart';

class DrawingStroke {
  const DrawingStroke({
    required this.points,
    required this.colorValue,
    required this.width,
    required this.opacity,
    required this.mode,
  });

  final List<CanvasPoint> points;
  final int colorValue;
  final double width;
  final double opacity;
  final DrawingMode mode;

  Color get color => Color(colorValue);

  factory DrawingStroke.fromMap(Map<String, dynamic> map) {
    final rawPoints = (map['points'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map>()
        .map(
          (point) => CanvasPoint.fromMap(
            Map<String, dynamic>.from(point as Map<dynamic, dynamic>),
          ),
        )
        .toList();

    final modeName = map['mode'] as String? ?? DrawingMode.pen.name;
    final mode = DrawingMode.values.firstWhere(
      (item) => item.name == modeName,
      orElse: () => DrawingMode.pen,
    );

    return DrawingStroke(
      points: rawPoints,
      colorValue: (map['colorValue'] as num?)?.toInt() ?? Colors.black.toARGB32(),
      width: (map['width'] as num?)?.toDouble() ?? 4,
      opacity: (map['opacity'] as num?)?.toDouble() ?? 1,
      mode: mode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'points': points.map((point) => point.toMap()).toList(),
      'colorValue': colorValue,
      'width': width,
      'opacity': opacity,
      'mode': mode.name,
    };
  }
}
