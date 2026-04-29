import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'drawing_layer.dart';

class Artwork {
  const Artwork({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.layers,
    required this.backgroundColorValue,
    required this.isFavorite,
    this.createdAt,
    this.updatedAt,
  });

  factory Artwork.empty({String ownerId = ''}) {
    return Artwork(
      id: '',
      ownerId: ownerId,
      title: '',
      layers: const [DrawingLayer.initial()],
      backgroundColorValue: Colors.white.toARGB32(),
      isFavorite: false,
    );
  }

  final String id;
  final String ownerId;
  final String title;
  final List<DrawingLayer> layers;
  final int backgroundColorValue;
  final bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get layerCount => layers.length;

  int get strokeCount {
    return layers.fold<int>(
      0,
      (sum, layer) => sum + layer.strokeCount,
    );
  }

  Artwork copyWith({
    String? id,
    String? ownerId,
    String? title,
    List<DrawingLayer>? layers,
    int? backgroundColorValue,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Artwork(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      layers: layers ?? this.layers,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Artwork.fromFirestore(String id, Map<String, dynamic> map) {
    return Artwork(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      title: map['title'] as String? ?? 'Tac pham moi',
      layers: _parseLayers(map['layers']),
      backgroundColorValue:
          (map['backgroundColorValue'] as num?)?.toInt() ??
              Colors.white.toARGB32(),
      isFavorite: map['isFavorite'] as bool? ?? false,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  factory Artwork.fromLocalMap(Map<String, dynamic> map) {
    return Artwork(
      id: map['id'] as String? ?? '',
      ownerId: map['ownerId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      layers: _parseLayers(map['layers']),
      backgroundColorValue:
          (map['backgroundColorValue'] as num?)?.toInt() ??
              Colors.white.toARGB32(),
      isFavorite: map['isFavorite'] as bool? ?? false,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'layers': layers.map((layer) => layer.toMap()).toList(),
      'backgroundColorValue': backgroundColorValue,
      'isFavorite': isFavorite,
    };
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'layers': layers.map((layer) => layer.toMap()).toList(),
      'backgroundColorValue': backgroundColorValue,
      'isFavorite': isFavorite,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static List<DrawingLayer> _parseLayers(dynamic rawLayers) {
    return (rawLayers as List<dynamic>? ?? <dynamic>[])
        .whereType<Map>()
        .map(
          (layer) => DrawingLayer.fromMap(
            Map<String, dynamic>.from(layer as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
