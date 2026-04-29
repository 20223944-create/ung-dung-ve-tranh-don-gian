import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../models/canvas_point.dart';
import '../models/drawing_layer.dart';
import '../models/drawing_mode.dart';
import '../models/drawing_stroke.dart';
import '../services/artwork_service.dart';
import '../services/auth_service.dart';
import '../services/draft_storage_service.dart';

class DrawingController extends ChangeNotifier {
  DrawingController({
    required ArtworkService artworkService,
    required AuthService authService,
    required DraftStorageService draftStorageService,
    Artwork? initialArtwork,
  })  : _artworkService = artworkService,
        _authService = authService,
        _draftStorageService = draftStorageService {
    if (initialArtwork != null) {
      loadArtwork(initialArtwork);
    } else {
      _resetArtworkState();
    }
  }

  final ArtworkService _artworkService;
  final AuthService _authService;
  final DraftStorageService _draftStorageService;

  Color _backgroundColor = Colors.white;

  List<DrawingLayer> _layers = <DrawingLayer>[DrawingLayer.initial()];
  int _activeLayerIndex = 0;
  List<Offset> _currentPoints = <Offset>[];
  Color _selectedColor = const Color(0xFF1E293B);
  double _strokeWidth = 4;
  double _opacity = 1;
  DrawingMode _currentMode = DrawingMode.pen;
  Size _canvasSize = Size.zero;
  String _artworkId = '';
  String _title = '';
  bool _isFavorite = false;
  DateTime? _createdAt;
  DateTime? _updatedAt;
  bool _isBusy = false;
  bool _hasUnsavedChanges = false;

  // Hỗ trợ Undo/Redo
  final List<List<DrawingLayer>> _history = [];
  final List<List<DrawingLayer>> _redoStack = [];

  List<DrawingLayer> get layers => _layers;
  int get activeLayerIndex => _activeLayerIndex;
  List<Offset> get currentPoints => _currentPoints;
  Color get selectedColor => _selectedColor;
  double get strokeWidth => _strokeWidth;
  double get opacity => _opacity;
  DrawingMode get currentMode => _currentMode;
  String get artworkId => _artworkId;
  String get title => _title;
  bool get isFavorite => _isFavorite;
  DateTime? get updatedAt => _updatedAt;
  bool get isBusy => _isBusy;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  bool get isEditingExistingArtwork => _artworkId.isNotEmpty;
  DrawingLayer get activeLayer => _layers[_activeLayerIndex];
  Color get backgroundColor => _backgroundColor;

  bool get canUndo => _layers.any((l) => l.strokes.isNotEmpty) || _layers.length > 1;
  bool get canRedo => _redoStack.isNotEmpty;

  void updateCanvasSize(Size size) {
    _canvasSize = size;
  }

  void loadArtwork(Artwork artwork) {
    _artworkId = artwork.id;
    _title = artwork.title;
    _isFavorite = artwork.isFavorite;
    _createdAt = artwork.createdAt;
    _updatedAt = artwork.updatedAt;
    _backgroundColor = Color(artwork.backgroundColorValue);
    _layers = artwork.layers.isEmpty
        ? <DrawingLayer>[DrawingLayer.initial()]
        : artwork.layers.map((l) => l.copyWith(strokes: List.from(l.strokes))).toList();
    _activeLayerIndex = 0;
    _hasUnsavedChanges = false;
    _history.clear();
    _redoStack.clear();
    notifyListeners();
  }

  void startStroke(Offset point) {
    _saveHistory();
    _currentPoints = [point];
    notifyListeners();
  }

  void updateStroke(Offset point) {
    if (_currentMode == DrawingMode.pen || _currentMode == DrawingMode.eraser) {
      _currentPoints.add(point);
    } else {
      if (_currentPoints.length > 1) _currentPoints[1] = point;
      else _currentPoints.add(point);
    }
    notifyListeners();
  }

  void endStroke() {
    if (_currentPoints.isEmpty || _canvasSize.isEmpty) {
      _currentPoints = [];
      notifyListeners();
      return;
    }

    final newStroke = DrawingStroke(
      points: _currentPoints.map((p) => CanvasPoint.fromOffset(p, _canvasSize)).toList(),
      colorValue: _currentMode == DrawingMode.eraser ? _backgroundColor.toARGB32() : _selectedColor.toARGB32(),
      width: _strokeWidth,
      opacity: _currentMode == DrawingMode.eraser ? 1 : _opacity,
      mode: _currentMode,
    );

    final updatedLayer = activeLayer.copyWith(
      strokes: [...activeLayer.strokes, newStroke],
    );
    _replaceLayer(_activeLayerIndex, updatedLayer);
    _currentPoints = [];
    _redoStack.clear();
    _markChanged();
  }

  void undo() {
    if (_history.isEmpty) return;
    _redoStack.add(_cloneLayers(_layers));
    _layers = _history.removeLast();
    if (_activeLayerIndex >= _layers.length) _activeLayerIndex = _layers.length - 1;
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _history.add(_cloneLayers(_layers));
    _layers = _redoStack.removeLast();
    notifyListeners();
  }

  void _saveHistory() {
    _history.add(_cloneLayers(_layers));
    if (_history.length > 30) _history.removeAt(0);
  }

  List<DrawingLayer> _cloneLayers(List<DrawingLayer> original) {
    return original.map((l) => l.copyWith(strokes: List.from(l.strokes))).toList();
  }

  void clearActiveLayer() {
    _saveHistory();
    _replaceLayer(_activeLayerIndex, activeLayer.copyWith(strokes: []));
    _markChanged();
  }

  void addLayer() {
    _saveHistory();
    final nextIndex = _layers.length + 1;
    _layers.add(DrawingLayer(
      id: 'layer_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Lớp $nextIndex',
      isVisible: true,
      strokes: [],
    ));
    _activeLayerIndex = _layers.length - 1;
    _markChanged();
  }

  void setBackgroundColor(Color color) {
    _saveHistory();
    _backgroundColor = color;
    _markChanged();
  }

  void selectLayer(int index) {
    if (index >= 0 && index < _layers.length) {
      _activeLayerIndex = index;
      notifyListeners();
    }
  }

  void toggleLayerVisibility(int index) {
    _layers[index] = _layers[index].copyWith(isVisible: !_layers[index].isVisible);
    _markChanged();
  }

  void removeLayer(int index) {
    if (_layers.length <= 1) return;
    _saveHistory();
    _layers.removeAt(index);
    if (_activeLayerIndex >= _layers.length) _activeLayerIndex = _layers.length - 1;
    _markChanged();
  }

  void setMode(DrawingMode mode) {
    _currentMode = mode;
    notifyListeners();
  }

  void setColor(Color color) {
    _selectedColor = color;
    notifyListeners();
  }

  void setStrokeWidth(double value) {
    _strokeWidth = value;
    notifyListeners();
  }

  void setOpacity(double value) {
    _opacity = value;
    notifyListeners();
  }

  void updateTitle(String value) {
    _title = value.trim();
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  Future<void> saveDraft() async {
    await _draftStorageService.saveDraft(_buildArtwork());
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  Future<void> clearDraft() async => await _draftStorageService.clearDraft();

  Future<String> saveToCloud({String? titleOverride}) async {
    final user = _authService.currentUser;
    if (user == null) throw StateError('Vui lòng đăng nhập để lưu trữ.');
    
    _isBusy = true;
    notifyListeners();
    try {
      final artwork = _buildArtwork().copyWith(
        title: (titleOverride ?? _title).isEmpty ? 'Tác phẩm chưa đặt tên' : (titleOverride ?? _title),
        updatedAt: DateTime.now(),
      );
      final id = await _artworkService.saveArtwork(uid: user.uid, artwork: artwork);
      _artworkId = id;
      _hasUnsavedChanges = false;
      return id;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Artwork _buildArtwork() {
    return Artwork(
      id: _artworkId,
      ownerId: _authService.currentUser?.uid ?? '',
      title: _title,
      layers: _cloneLayers(_layers),
      backgroundColorValue: _backgroundColor.toARGB32(),
      isFavorite: _isFavorite,
      createdAt: _createdAt,
      updatedAt: DateTime.now(),
    );
  }

  void _replaceLayer(int index, DrawingLayer layer) {
    _layers[index] = layer;
  }

  void _markChanged() {
    _hasUnsavedChanges = true;
    _updatedAt = DateTime.now();
    notifyListeners();
  }

  void _resetArtworkState() {
    _artworkId = '';
    _title = '';
    _layers = [DrawingLayer.initial().copyWith(name: 'Lớp 1')];
    _activeLayerIndex = 0;
    _backgroundColor = Colors.white;
    _hasUnsavedChanges = false;
  }
}
