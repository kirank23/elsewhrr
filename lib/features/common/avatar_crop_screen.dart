import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Move and zoom a picture under a circle. Pops the square around that circle
/// as a PNG, or null when cancelled.
class AvatarCropScreen extends StatefulWidget {
  const AvatarCropScreen({super.key, required this.image});

  final ui.Image image;

  /// Sides of the saved picture.
  static const int output = 512;

  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  static const double _maxZoom = 4;

  final TransformationController _view = TransformationController();
  double _side = 0;
  bool _saving = false;

  /// The whole picture, its shorter side as wide as the circle.
  Size get _fitted {
    final w = widget.image.width.toDouble(), h = widget.image.height.toDouble();
    final k = _side / math.min(w, h);
    return Size(w * k, h * k);
  }

  double get _zoom => _view.value.getMaxScaleOnAxis();

  void _place(double zoom, Offset corner) {
    final s = _fitted * zoom;
    final x = corner.dx.clamp(_side - s.width, 0.0), y = corner.dy.clamp(_side - s.height, 0.0);
    _view.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  /// Keeps what is in the middle of the circle in the middle.
  void _zoomTo(double zoom) {
    final at = _view.value.getTranslation();
    final middle = Offset(_side / 2, _side / 2);
    _place(zoom, middle - (middle - Offset(at.x, at.y)) * (zoom / _zoom));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final at = _view.value.getTranslation();
    final perPixel = _fitted.width * _zoom / widget.image.width;
    final from = Rect.fromLTWH(-at.x / perPixel, -at.y / perPixel, _side / perPixel, _side / perPixel);
    const to = Rect.fromLTWH(0, 0, 1.0 * AvatarCropScreen.output, 1.0 * AvatarCropScreen.output);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(widget.image, from, to, Paint()..filterQuality = FilterQuality.medium);
    final picture = recorder.endRecording();
    final image = await picture.toImage(AvatarCropScreen.output, AvatarCropScreen.output);
    picture.dispose();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (!mounted) return;
    if (png == null) {
      setState(() => _saving = false);
      Toast.show(context, 'That photo couldn’t be cropped. Try another.', kind: ToastKind.error);
      return;
    }
    Navigator.of(context).pop(png.buffer.asUint8List());
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: TopBar(title: 'Crop your photo', subtitle: 'Drag to move, pinch to zoom.', onBack: () => Navigator.of(context).pop()),
      bottomBar: AppButton(label: 'Use photo', variant: AppButtonVariant.sun, tall: true, loading: _saving, onPressed: _saving ? null : _save),
      body: LayoutBuilder(
        builder: (context, c) {
          final side = math.min(math.min(c.maxWidth - AppSpacing.page * 2, 440), math.max(160, c.maxHeight - 110)).toDouble();
          if (side != _side) {
            // First layout, or the screen turned: start from the middle.
            _side = side;
            final s = _fitted;
            _place(1, Offset((side - s.width) / 2, (side - s.height) / 2));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: AppSpacing.sm),
            child: Center(
              child: SizedBox(
                width: side,
                child: Column(
                  children: <Widget>[
                    Semantics(
                      label: 'Your photo. Only what is inside the circle is shown on your profile.',
                      image: true,
                      child: SizedBox.square(
                        dimension: side,
                        child: ClipRRect(
                          borderRadius: AppRadii.cardR,
                          child: CustomPaint(
                            foregroundPainter: const _CircleMask(),
                            child: InteractiveViewer(
                              transformationController: _view,
                              constrained: false,
                              maxScale: _maxZoom,
                              minScale: 1,
                              child: SizedBox.fromSize(
                                size: _fitted,
                                child: RawImage(image: widget.image, fit: BoxFit.fill),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ValueListenableBuilder<Matrix4>(
                      valueListenable: _view,
                      builder: (_, _, _) => Row(
                        children: <Widget>[
                          const AppIcon(Icons.photo_size_select_small_rounded),
                          Expanded(
                            child: Slider(
                              value: _zoom.clamp(1, _maxZoom).toDouble(),
                              min: 1,
                              max: _maxZoom,
                              semanticFormatterCallback: (v) => 'Zoom ${(v * 100).round()} percent',
                              onChanged: _zoomTo,
                            ),
                          ),
                          const AppIcon(Icons.photo_size_select_actual_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CircleMask extends CustomPainter {
  const _CircleMask();

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 3);
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(circle),
        Paint()..color = AppColors.ink.withValues(alpha: 0.55),
      )
      ..drawOval(
        circle,
        Paint()
          ..color = AppColors.sun
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
  }

  @override
  bool shouldRepaint(_CircleMask old) => false;
}

/// Opens the cropper on [bytes]. Throws when they aren't a picture.
Future<Uint8List?> cropAvatar(BuildContext context, Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  codec.dispose();
  if (!context.mounted) {
    frame.image.dispose();
    return null;
  }
  final route = MaterialPageRoute<Uint8List>(fullscreenDialog: true, builder: (_) => AvatarCropScreen(image: frame.image));
  // Freed only once the page has finished closing.
  unawaited(route.completed.then((_) => frame.image.dispose()));
  return Navigator.of(context, rootNavigator: true).push(route);
}
