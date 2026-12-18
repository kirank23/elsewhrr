import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Elsewhrr logo files in `assets/brand/` (DESIGN_SYSTEM.md 2a).
enum BrandMark {
  /// Ticket and wordmark side by side: Welcome.
  horizontal('elsewhrr-logo-horizontal.svg', 1022 / 230),

  /// Ticket above the wordmark: splash.
  stacked('elsewhrr-logo-stacked.svg', 640 / 500),

  /// Horizontal logo for dark backgrounds.
  onInk('elsewhrr-logo-on-ink.svg', 1082 / 270),

  /// Wordmark alone: story cards.
  wordmark('elsewhrr-wordmark.svg', 802 / 210),

  /// White wordmark: admin sidebar.
  wordmarkWhite('elsewhrr-wordmark-white.svg', 802 / 210),

  /// One-colour wordmark: print.
  wordmarkBlack('elsewhrr-wordmark-black.svg', 802 / 210),

  /// The ticket alone: support and team avatar.
  icon('elsewhrr-icon.svg', 1);

  const BrandMark(this.file, this.aspectRatio);

  final String file;

  /// Width divided by height, from the file's viewBox.
  final double aspectRatio;

  String get asset => 'assets/brand/$file';
}

/// Draws one of the logo files at a fixed [height]. Never recoloured or
/// stretched: the width follows the file's own proportions.
class BrandLogo extends StatelessWidget {
  const BrandLogo(this.mark, {super.key, required this.height, this.semanticLabel = 'Elsewhrr'});

  final BrandMark mark;
  final double height;

  /// Null hides the logo from screen readers (when text nearby already says
  /// the name).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset(mark.asset, height: height, width: height * mark.aspectRatio, excludeFromSemantics: true);
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: picture);
    return Semantics(label: label, image: true, child: picture);
  }
}
