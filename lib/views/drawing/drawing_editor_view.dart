import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide PointMode;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../controllers/drawing_controller.dart';
import '../../core/app_scope.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/artwork.dart';
import '../../models/drawing_layer.dart';
import '../../models/drawing_mode.dart';

class DrawingEditorView extends StatefulWidget {
  const DrawingEditorView({
    super.key,
    this.initialArtwork,
    this.launchedFromDraft = false,
  });

  final Artwork? initialArtwork;
  final bool launchedFromDraft;

  @override
  State<DrawingEditorView> createState() => _DrawingEditorViewState();
}

class _DrawingEditorViewState extends State<DrawingEditorView> {
  static const _palette = <Color>[
    Color(0xFF1E293B),
    Color(0xFF0F766E),
    Color(0xFFE76F51),
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFEAB308),
    Color(0xFF8B5CF6),
    Color(0xFFDC2626),
    Color(0xFFEC4899),
    Color(0xFFF97316),
  ];

  final _screenshotController = ScreenshotController();
  final _titleController = TextEditingController();
  final _canvasKey = GlobalKey();

  DrawingController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;

    final dependencies = AppScope.of(context);
    _controller = DrawingController(
      artworkService: dependencies.artworkService,
      authService: dependencies.authService,
      draftStorageService: dependencies.draftStorageService,
      initialArtwork: widget.initialArtwork,
    )..addListener(_syncTitleField);

    _titleController.text = _controller!.title;
  }

  @override
  void dispose() {
    _controller?.removeListener(_syncTitleField);
    _controller?.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<bool> _handleWillPop() async {
    final controller = _controller!;
    if (!controller.hasUnsavedChanges) return true;

    final action = await showDialog<_ExitAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tác phẩm chưa lưu'),
        content: const Text('Lưu bản nháp trước khi rời khỏi phòng vẽ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_ExitAction.cancel),
            child: const Text('Tiếp tục vẽ'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_ExitAction.discard),
            child: Text('Hủy bỏ', style: TextStyle(color: Colors.red.shade700)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_ExitAction.saveDraft),
            child: const Text('Lưu nháp'),
          ),
        ],
      ),
    );

    if (action == _ExitAction.saveDraft) {
      await controller.saveDraft();
      if (mounted) showAppSnackBar(context, 'Đã lưu bản nháp.');
      return true;
    }
    return action == _ExitAction.discard;
  }

  Future<void> _saveToCloud() async {
    final title = _titleController.text.trim();
    try {
      await _controller!.saveToCloud(titleOverride: title);
      if (mounted) showAppSnackBar(context, 'Đã đồng bộ lên Cloud.');
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  Future<void> _exportImage() async {
    final imageBytes = await _captureImageBytes();
    if (imageBytes == null) return;
    if (!await _ensureMediaPermission()) {
      if (mounted) showAppSnackBar(context, 'Cần cấp quyền truy cập để lưu ảnh.', isError: true);
      return;
    }
    try {
      await ImageGallerySaverPlus.saveImage(imageBytes, quality: 100, name: 'ArtStudio_${DateTime.now().millisecondsSinceEpoch}');
      if (mounted) showAppSnackBar(context, 'Đã lưu ảnh thành công.');
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  Future<void> _shareImage() async {
    final imageBytes = await _captureImageBytes();
    if (imageBytes == null) return;
    final title = _titleController.text.trim().isEmpty ? 'ArtStudio' : _titleController.text.trim();
    try {
      await Share.shareXFiles([XFile.fromData(imageBytes, mimeType: 'image/png', name: '$title.png')], text: 'Tác phẩm sáng tạo từ Art Studio');
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    }
  }

  Future<Uint8List?> _captureImageBytes() async {
    try {
      return await _screenshotController.capture(pixelRatio: 2);
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
      return null;
    }
  }

  Future<bool> _ensureMediaPermission() async {
    if (kIsWeb) return true;
    final status = await [Permission.photos, Permission.storage].request();
    return status.values.any((s) => s.isGranted || s.isLimited);
  }

  void _syncTitleField() {
    final controller = _controller;
    if (controller == null || _titleController.text == controller.title) return;
    _titleController.value = TextEditingValue(
      text: controller.title,
      selection: TextSelection.collapsed(offset: controller.title.length),
    );
  }

  Offset _localPositionFrom(Offset globalPosition) {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.globalToLocal(globalPosition);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller!;
    return PopScope(
      canPop: !controller.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handleWillPop();
        if (shouldPop && mounted) {
          Navigator.pop(context);
        }
      },
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          appBar: _buildModernAppBar(controller),
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: _buildCanvas(controller)),
                  _buildFloatingToolbar(controller),
                ],
              ),
              if (controller.isBusy) const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar(DrawingController controller) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      foregroundColor: const Color(0xFF1E293B),
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: () async {
          final shouldPop = await _handleWillPop();
          if (shouldPop && mounted) Navigator.pop(context);
        },
      ),
      centerTitle: true,
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: IntrinsicWidth(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: TextField(
                  controller: _titleController,
                  onChanged: controller.updateTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Chưa đặt tên...',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                controller.hasUnsavedChanges ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
                size: 14,
                color: controller.hasUnsavedChanges ? Colors.orange : Colors.green,
              ),
            ],
          ),
        ),
      ),
      actions: [
        _appBarAction(
          icon: Icons.undo_rounded,
          onTap: controller.canUndo ? controller.undo : null,
          tooltip: 'Hoàn tác',
        ),
        _appBarAction(
          icon: Icons.redo_rounded,
          onTap: controller.canRedo ? controller.redo : null,
          tooltip: 'Làm lại',
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            onPressed: controller.isBusy ? null : _saveToCloud,
            icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF2563EB), size: 28),
            tooltip: 'Lưu & Hoàn tất',
          ),
        ),
        _buildMenu(controller),
      ],
    );
  }

  Widget _appBarAction({required IconData icon, required VoidCallback? onTap, required String tooltip}) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 22),
      onPressed: onTap,
      tooltip: tooltip,
    );
  }

  Widget _buildMenu(DrawingController controller) {
    return PopupMenuButton<_DrawingMenuAction>(
      icon: const Icon(Icons.more_horiz_rounded),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (action) async {
        switch (action) {
          case _DrawingMenuAction.export: await _exportImage(); break;
          case _DrawingMenuAction.share: await _shareImage(); break;
          case _DrawingMenuAction.clearLayer: controller.clearActiveLayer(); break;
          case _DrawingMenuAction.bgWhite: controller.setBackgroundColor(Colors.white); break;
          case _DrawingMenuAction.bgBeige: controller.setBackgroundColor(const Color(0xFFF5F5DC)); break;
          case _DrawingMenuAction.bgGray: controller.setBackgroundColor(const Color(0xFFE5E7EB)); break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: _DrawingMenuAction.export, child: ListTile(leading: Icon(Icons.download_rounded), title: Text('Lưu ảnh vào máy'), contentPadding: EdgeInsets.zero)),
        const PopupMenuItem(value: _DrawingMenuAction.share, child: ListTile(leading: Icon(Icons.share_rounded), title: Text('Chia sẻ'), contentPadding: EdgeInsets.zero)),
        const PopupMenuDivider(),
        const PopupMenuItem(value: _DrawingMenuAction.bgWhite, child: ListTile(leading: Icon(Icons.square, color: Colors.white), title: Text('Nền trắng'), contentPadding: EdgeInsets.zero)),
        const PopupMenuItem(value: _DrawingMenuAction.bgBeige, child: ListTile(leading: Icon(Icons.square, color: Color(0xFFF5F5DC)), title: Text('Nền giấy'), contentPadding: EdgeInsets.zero)),
        const PopupMenuDivider(),
        const PopupMenuItem(value: _DrawingMenuAction.clearLayer, child: ListTile(leading: Icon(Icons.layers_clear_outlined, color: Colors.red), title: Text('Xóa toàn bộ lớp'), contentPadding: EdgeInsets.zero)),
      ],
    );
  }

  Widget _buildCanvas(DrawingController controller) {
    return Container(
      key: _canvasKey,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: controller.backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          WidgetsBinding.instance.addPostFrameCallback((_) => controller.updateCanvasSize(size));
          return Screenshot(
            controller: _screenshotController,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => controller.startStroke(_localPositionFrom(d.globalPosition)),
              onPanUpdate: (d) => controller.updateStroke(_localPositionFrom(d.globalPosition)),
              onPanEnd: (_) => controller.endStroke(),
              child: CustomPaint(
                size: Size.infinite,
                painter: _DrawingPainter(
                  layers: controller.layers,
                  currentPoints: controller.currentPoints,
                  currentMode: controller.currentMode,
                  currentColor: controller.selectedColor,
                  currentWidth: controller.strokeWidth,
                  currentOpacity: controller.opacity,
                  backgroundColor: controller.backgroundColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloatingToolbar(DrawingController controller) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: const Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: DrawingMode.values.map((mode) {
                final isSelected = controller.currentMode == mode;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: IconButton(
                    icon: Icon(mode.icon, color: isSelected ? const Color(0xFF2563EB) : Colors.blueGrey),
                    onPressed: () => controller.setMode(mode),
                    style: IconButton.styleFrom(backgroundColor: isSelected ? const Color(0xFFDBEAFE) : Colors.transparent),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _palette.map((color) {
                      final isSelected = controller.selectedColor.toARGB32() == color.toARGB32();
                      return GestureDetector(
                        onTap: () => controller.setColor(color),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 28, height: 28,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.transparent, width: 2.5)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Container(width: 1, height: 24, color: Colors.black12, margin: const EdgeInsets.symmetric(horizontal: 12)),
              _buildLayerButton(controller),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.line_weight, size: 18, color: Colors.blueGrey),
              Expanded(
                child: Slider(
                  value: controller.strokeWidth,
                  min: 1, max: 30,
                  activeColor: const Color(0xFF2563EB),
                  onChanged: controller.setStrokeWidth,
                ),
              ),
              Text('${controller.strokeWidth.round()}px', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLayerButton(DrawingController controller) {
    return InkWell(
      onTap: () => _showLayerSheet(controller),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            const Icon(Icons.layers_rounded, size: 16, color: Color(0xFF2563EB)),
            const SizedBox(width: 4),
            Text('${controller.layers.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  void _showLayerSheet(DrawingController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Lớp vẽ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.add_circle_outline, color: Color(0xFF2563EB)), onPressed: () { controller.addLayer(); Navigator.pop(context); }),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: controller.layers.length,
                itemBuilder: (context, i) {
                  final layer = controller.layers[i];
                  final isSelected = controller.activeLayerIndex == i;
                  return ListTile(
                    selected: isSelected,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    selectedTileColor: const Color(0xFFF1F5F9),
                    leading: Icon(layer.isVisible ? Icons.visibility : Icons.visibility_off),
                    title: Text(layer.name),
                    onTap: () { controller.selectLayer(i); Navigator.pop(context); },
                    trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF2563EB)) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  _DrawingPainter({required this.layers, required this.currentPoints, required this.currentMode, required this.currentColor, required this.currentWidth, required this.currentOpacity, required this.backgroundColor});
  final List<DrawingLayer> layers;
  final List<Offset> currentPoints;
  final DrawingMode currentMode;
  final Color currentColor;
  final double currentWidth;
  final double currentOpacity;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final layer in layers.reversed) {
      if (!layer.isVisible) continue;
      for (final stroke in layer.strokes) {
        final points = stroke.points.map((p) => p.toOffset(size)).toList();
        final paint = Paint()..color = stroke.color.withValues(alpha: stroke.opacity)..strokeWidth = stroke.width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..style = PaintingStyle.stroke;
        _drawShape(canvas, points, paint, stroke.mode);
      }
    }
    if (currentPoints.isNotEmpty) {
      final paint = Paint()..color = currentMode == DrawingMode.eraser ? backgroundColor.withValues(alpha: 0.5) : currentColor.withValues(alpha: currentOpacity)..strokeWidth = currentWidth..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..style = PaintingStyle.stroke;
      _drawShape(canvas, currentPoints, paint, currentMode);
    }
  }

  void _drawShape(Canvas canvas, List<Offset> points, Paint paint, DrawingMode mode) {
    if (points.isEmpty) return;
    if (mode == DrawingMode.pen || mode == DrawingMode.eraser) {
      if (points.length == 1) { canvas.drawPoints(PointMode.points, points, paint); return; }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length - 1; i++) {
        final mid = Offset((points[i].dx + points[i+1].dx) / 2, (points[i].dy + points[i+1].dy) / 2);
        path.quadraticBezierTo(points[i].dx, points[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(points.last.dx, points.last.dy);
      canvas.drawPath(path, paint);
    } else if (points.length >= 2) {
      switch (mode) {
        case DrawingMode.line: canvas.drawLine(points.first, points.last, paint); break;
        case DrawingMode.rectangle: canvas.drawRect(Rect.fromPoints(points.first, points.last), paint); break;
        case DrawingMode.circle: canvas.drawCircle(points.first, (points.last - points.first).distance, paint); break;
        default: break;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter old) => true;
}

enum _ExitAction { cancel, discard, saveDraft }
enum _DrawingMenuAction { export, share, clearLayer, bgWhite, bgBeige, bgGray }
