import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'app_icon.dart';

/// Small uppercase label used for celebratory and promotional moments.
class Sticker extends StatelessWidget {
  const Sticker(
    this.text, {
    super.key,
    this.color = AppColors.sun,
    this.textColor,
    this.angle = 0,
    this.icon,
    this.shadow = true,
    this.compact = false,
  });

  final String text;
  final Color color;

  /// Defaults to the readable colour for [color].
  final Color? textColor;

  /// Degrees, between −4 and 4.
  final double angle;
  final IconData? icon;
  final bool shadow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.onTag(color);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Transform.rotate(
        angle: AppTilt.radians(angle),
        child: Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 5,
          ),
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadii.stickerR,
            boxShadow: shadow ? AppShadows.popSmall : AppShadows.none,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                AppIcon(icon, size: compact ? 12 : 14, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  text.toUpperCase(),
                  style: AppText.sticker.copyWith(
                    color: fg,
                    fontSize: compact ? 10 : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The marigold block behind one highlighted word.
class Highlight extends StatelessWidget {
  const Highlight(
    this.word, {
    super.key,
    this.style = AppText.h1,
    this.color = AppColors.sun,
    this.textScaler,
  });

  final String word;
  final TextStyle style;
  final Color color;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: AppTilt.radians(AppTilt.highlight),
      child: Container(
        margin: const EdgeInsets.only(top: 2, bottom: 3),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadii.smR,
          boxShadow: AppShadows.pop,
        ),
        child: Text(
          word,
          style: style.copyWith(color: AppColors.onTag(color)),
          textScaler: textScaler,
        ),
      ),
    );
  }
}

/// A headline with one word on a marigold block. By default the last word is
/// highlighted; pass [highlight] to choose another, or '' for none.
class HighlightText extends StatelessWidget {
  const HighlightText(
    this.text, {
    super.key,
    this.highlight,
    this.style = AppText.h1,
    this.textAlign,
    this.header = true,
    this.highlighted = false,
  });

  final String text;
  final String? highlight;
  final TextStyle style;
  final TextAlign? textAlign;
  final bool header;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final word = highlight ?? text.trim().split(RegExp(r'\s+')).last;
    final at = word.isEmpty ? -1 : text.lastIndexOf(word);
    return Semantics(
      header: header,
      label: text,
      excludeSemantics: true,
      child: !highlighted || at < 0
          ? Text(text, style: style, textAlign: textAlign)
          : Text.rich(
              TextSpan(
                style: style,
                children: <InlineSpan>[
                  if (at > 0) TextSpan(text: text.substring(0, at)),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    // Text.rich already scales inline widgets.
                    child: Highlight(
                      word,
                      style: style,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                  if (at + word.length < text.length)
                    TextSpan(text: text.substring(at + word.length)),
                ],
              ),
              textAlign: textAlign,
            ),
    );
  }
}
