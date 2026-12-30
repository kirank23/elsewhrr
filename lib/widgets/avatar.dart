import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/extensions/iterable_x.dart';
import '../theme/theme.dart';
import 'brand_logo.dart';

/// Round avatar with an ink ring: user photo if set, else initials on a
/// stable colour. [ring] adds a marigold halo (Star Hosts, your own profile).
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.url, this.size = AppSizes.avatarMd, this.ring = false});

  final String name;
  final String? url;
  final double size;
  final bool ring;

  static const List<Color> _palette = <Color>[AppColors.sunLight, AppColors.sky, AppColors.greenLight, AppColors.violetLight, AppColors.dangerLight];

  @override
  Widget build(BuildContext context) {
    // Messages from Elsewhrr itself.
    final team = name.startsWith('Elsewhrr');
    final bg = team ? AppColors.sky : _palette[name.codeUnits.fold<int>(0, (a, b) => a + b) % _palette.length];
    Widget inner;
    final u = url;
    if (u != null && u.startsWith('http')) {
      inner = CachedNetworkImage(imageUrl: u, fit: BoxFit.cover, width: size, height: size);
    } else if (u != null && u.startsWith('file://')) {
      inner = Image.file(File(Uri.parse(u).toFilePath()), fit: BoxFit.cover, width: size, height: size, cacheWidth: (size * 3).round());
    } else if (team) {
      inner = Center(child: BrandLogo(BrandMark.icon, height: size * 0.78, semanticLabel: null));
    } else {
      inner = Center(
        // Sized to the circle, which doesn't grow with the text.
        child: Text(
          name.initials,
          style: AppText.title.copyWith(fontSize: size * 0.36, height: 1),
          textScaler: TextScaler.noScaling,
        ),
      );
    }
    return Semantics(
      label: '$name avatar',
      image: true,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        // Over the photo: under it, the ring would show at the four sides only.
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: AppSizes.outline),
        ),
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: ring ? Border.all(color: AppColors.sun, width: 4, strokeAlign: BorderSide.strokeAlignOutside) : null,
        ),
        child: ClipOval(child: inner),
      ),
    );
  }
}

/// Overlapping avatars with "+N".
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.names, this.size = AppSizes.avatarSm, this.max = 4, this.urls = const <String?>[]});

  final List<String> names;
  final List<String?> urls;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = names.take(max).toList();
    final extra = names.length - shown.length;
    final count = shown.length + (extra > 0 ? 1 : 0);
    final width = count == 0 ? 0.0 : size + (count - 1) * (size - 8);
    return Semantics(
      label: names.isEmpty ? 'No one yet' : '${names.take(3).join(', ')}${names.length > 3 ? ' and ${names.length - 3} more' : ''}',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: size,
        child: Stack(
          children: <Widget>[
            for (int i = 0; i < shown.length; i++)
              Positioned(
                left: i * (size - 8),
                child: Avatar(name: shown[i], url: i < urls.length ? urls[i] : null, size: size),
              ),
            if (extra > 0)
              Positioned(
                left: shown.length * (size - 8),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                    border: Border.all(width: AppSizes.outline),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+$extra',
                    style: AppText.caption.copyWith(color: AppColors.onInk, fontSize: 11, height: 1),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
