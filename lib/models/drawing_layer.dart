import 'drawing_stroke.dart';

class DrawingLayer {
  const DrawingLayer({
    required this.id,
    required this.name,
    required this.isVisible,
    required this.strokes,
  });

  const DrawingLayer.initial()
      : id = 'layer_1',
        name = 'Lop 1',
        isVisible = true,
        strokes = const <DrawingStroke>[];

  final String id;
  final String name;
  final bool isVisible;
  final List<DrawingStroke> strokes;

  int get strokeCount => strokes.length;

  DrawingLayer copyWith({
    String? id,
    String? name,
    bool? isVisible,
    List<DrawingStroke>? strokes,
  }) {
    return DrawingLayer(
      id: id ?? this.id,
      name: name ?? this.name,
      isVisible: isVisible ?? this.isVisible,
      strokes: strokes ?? this.strokes,
    );
  }

  factory DrawingLayer.fromMap(Map<String, dynamic> map) {
    final rawStrokes = (map['strokes'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map>()
        .map(
          (stroke) => DrawingStroke.fromMap(
            Map<String, dynamic>.from(stroke as Map<dynamic, dynamic>),
          ),
        )
        .toList();

    return DrawingLayer(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Lop',
      isVisible: map['isVisible'] as bool? ?? true,
      strokes: rawStrokes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'isVisible': isVisible,
      'strokes': strokes.map((stroke) => stroke.toMap()).toList(),
    };
  }
}
