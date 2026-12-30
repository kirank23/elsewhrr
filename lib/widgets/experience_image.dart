import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/asset_catalog.dart';
import '../theme/theme.dart';
import 'app_icon.dart';
import 'category_art.dart';

/// Shows an experience photo: a bundled asset if present, a user photo
/// (file/http), else a painted gradient + category-icon placeholder.
class ExperienceImage extends StatelessWidget {
  const ExperienceImage({
    super.key,
    required this.url,
    required this.categoryId,
    required this.alt,
    this.heroTag,
    this.height,
    this.width,
    this.borderRadius = BorderRadius.zero,
    this.cacheWidth = 900,
    this.variant = 0,
    this.drawn = false,
  });

  /// Whether [url] is a photo that can be shown, not drawn artwork.
  static bool hasPhoto(String url) =>
      url.startsWith('assets/') ? AssetCatalog.has(url) : url.startsWith('http') || url.startsWith('file://') || url.startsWith('data:image/');

  /// Decoded once each, so a rebuild doesn't load the picture again.
  static final Map<String, Uint8List> _inline = <String, Uint8List>{};

  final String url;
  final String categoryId;
  final String alt;
  final Object? heroTag;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;
  final int cacheWidth;
  final int variant;

  /// With no photo, shows our own drawing for the category instead of an icon.
  final bool drawn;

  @override
  Widget build(BuildContext context) {
    Widget img;
    final Widget placeholder = drawn ? CategoryArt(categoryId, about: alt) : ImagePlaceholder(categoryId: categoryId, seed: url.hashCode + variant);
    if (url.startsWith('assets/') && AssetCatalog.has(url)) {
      img = Image.asset(url, fit: BoxFit.cover, cacheWidth: cacheWidth, width: width, height: height, errorBuilder: (_, _, _) => placeholder);
    } else if (url.startsWith('http')) {
      img = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
        memCacheWidth: cacheWidth,
      );
    } else if (url.startsWith('file://')) {
      img = Image.file(File(Uri.parse(url).toFilePath()), fit: BoxFit.cover, cacheWidth: cacheWidth, errorBuilder: (_, _, _) => placeholder);
    } else if (url.startsWith('data:image/')) {
      img = Image.memory(
        _inline[url] ??= UriData.parse(url).contentAsBytes(),
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => placeholder,
      );
    } else {
      img = placeholder;
    }
    Widget out = Semantics(
      image: true,
      label: alt,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(width: width, height: height, child: img),
      ),
    );
    if (heroTag != null) out = Hero(tag: heroTag!, child: out);
    return out;
  }
}

/// Tasteful generated art: category gradient, soft shapes and a big icon.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, required this.categoryId, this.seed = 0});

  final String categoryId;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.categoryGradients[categoryId] ?? const <Color>[AppColors.sky, AppColors.royal];
    return CustomPaint(
      painter: _PlaceholderPainter(colors, seed),
      child: LayoutBuilder(
        builder: (context, c) => Center(
          child: AppIcon(
            AppIcons.of(categoryId),
            size: math.min(c.maxWidth, c.maxHeight.isFinite ? c.maxHeight : c.maxWidth) * 0.28,
            color: AppColors.onInk.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderPainter extends CustomPainter {
  _PlaceholderPainter(this.colors, this.seed);

  final List<Color> colors;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = math.Random(seed);
    canvas.drawRect(
      rect,
      Paint()..shader = LinearGradient(begin: Alignment(-1 + r.nextDouble(), -1), end: Alignment(1 - r.nextDouble(), 1), colors: colors).createShader(rect),
    );
    // Sun disc.
    canvas.drawCircle(
      Offset(size.width * (0.15 + r.nextDouble() * 0.7), size.height * (0.15 + r.nextDouble() * 0.2)),
      size.shortestSide * (0.12 + r.nextDouble() * 0.08),
      Paint()..color = AppColors.sunLight.withValues(alpha: 0.45),
    );
    // Two layered hills / waves.
    for (int layer = 0; layer < 2; layer++) {
      final base = size.height * (0.68 + layer * 0.12);
      final amp = size.height * (0.06 + r.nextDouble() * 0.06);
      final phase = r.nextDouble() * math.pi * 2;
      final path = Path()..moveTo(0, base);
      for (double x = 0; x <= size.width; x += size.width / 24) {
        path.lineTo(x, base + math.sin(x / size.width * math.pi * 2 + phase) * amp);
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = AppColors.ink.withValues(alpha: 0.08 + layer * 0.06));
    }
  }

  @override
  bool shouldRepaint(covariant _PlaceholderPainter old) => old.seed != seed || old.colors != colors;
}
