import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Shimmer placeholder. 1.2 s left-to-right sweep; static grey with
/// reduce-motion. Wrap several [SkeletonBox]es in one [Skeleton].
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.shimmer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: 'Loading',
      liveRegion: true,
      child: ExcludeSemantics(
        child: still
            ? widget.child
            : AnimatedBuilder(
                animation: _c,
                child: widget.child,
                builder: (context, child) {
                  final t = _c.value;
                  return ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (rect) => LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: const <Color>[AppColors.track, AppColors.skeletonHighlight, AppColors.track],
                      stops: <double>[(t - 0.3).clamp(0, 1), t, (t + 0.3).clamp(0, 1)],
                    ).createShader(rect),
                    child: child,
                  );
                },
              ),
      ),
    );
  }
}

/// A grey block inside a [Skeleton].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = AppRadii.xs});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: AppColors.track, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

/// Lines of text placeholder.
class SkeletonText extends StatelessWidget {
  const SkeletonText({super.key, this.lines = 3, this.lastLineFactor = 0.6});

  final int lines;
  final double lastLineFactor;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: LayoutBuilder(
        // Never scrolls; clips lines that don't fit short viewports.
        builder: (context, c) => SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < lines; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                SkeletonBox(width: i == lines - 1 ? c.maxWidth * lastLineFactor : c.maxWidth),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Card-shaped placeholder: image + two text lines.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.imageHeight = AppSizes.cardImage, this.width});

  final double imageHeight;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      // The sweep stays inside the card, or it would paint over its shape.
      child: Container(
        decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.cardR),
        clipBehavior: Clip.antiAlias,
        child: Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SkeletonBox(height: imageHeight, radius: 0),
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SkeletonBox(width: 180, height: 16),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 120),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where a list of big photo cards will be ("See all").
class SkeletonCards extends StatelessWidget {
  const SkeletonCards({super.key, required this.imageHeight, this.count = 3});

  final double imageHeight;
  final int count;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    padding: AppSpacing.pageInsets,
    child: Column(
      children: <Widget>[
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SkeletonCard(imageHeight: imageHeight, width: double.infinity),
          ),
      ],
    ),
  );
}

/// Where search results will be: a square photo with lines beside it.
class SkeletonPhotoRows extends StatelessWidget {
  const SkeletonPhotoRows({super.key, required this.photo, this.count = 5});

  final double photo;
  final int count;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SkeletonBox(width: 96, height: 16),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBox(width: photo, height: photo, radius: AppRadii.card),
                  const SizedBox(width: AppSpacing.md),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SkeletonBox(height: 16),
                        SizedBox(height: AppSpacing.sm),
                        FractionallySizedBox(widthFactor: 0.8, child: SkeletonBox(height: 12)),
                        SizedBox(height: AppSpacing.sm),
                        FractionallySizedBox(widthFactor: 0.6, child: SkeletonBox(height: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Where a grid of photos with a title under each will be.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({super.key, required this.columnsFor, this.gap = AppSpacing.md, this.aspectRatio = 1, this.rows = 3});

  /// How many fit in this width; the same sum as the real grid.
  final int Function(double width) columnsFor;
  final double gap;
  final double aspectRatio;
  final int rows;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: LayoutBuilder(
      builder: (context, c) {
        final columns = columnsFor(c.maxWidth);
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
          child: Column(
            children: <Widget>[
              for (var r = 0; r < rows; r++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  child: Row(
                    children: <Widget>[
                      for (var i = 0; i < columns; i++) ...<Widget>[
                        if (i > 0) SizedBox(width: gap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              AspectRatio(
                                aspectRatio: aspectRatio,
                                child: const SkeletonBox(radius: AppRadii.card),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const SkeletonBox(height: 14),
                              const SizedBox(height: AppSpacing.xs),
                              const FractionallySizedBox(widthFactor: 0.6, child: SkeletonBox(height: 12)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// Vertical list of row placeholders.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6, this.withAvatar = true, this.padding = AppSpacing.pageInsets});

  final int count;
  final bool withAvatar;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // Never scrolls; clips rows that don't fit short viewports.
    return Skeleton(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Column(
          children: <Widget>[
            for (int i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    if (withAvatar) ...<Widget>[
                      const SkeletonBox(width: AppSizes.avatarMd, height: AppSizes.avatarMd, radius: AppRadii.pill),
                      const SizedBox(width: AppSpacing.md),
                    ],
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SkeletonBox(height: 14),
                          SizedBox(height: AppSpacing.sm),
                          FractionallySizedBox(widthFactor: 0.6, child: SkeletonBox(height: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Generic page skeleton: a header block, a card and a list.
class SkeletonPage extends StatelessWidget {
  const SkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: <Widget>[
          Padding(padding: AppSpacing.pageInsets, child: SkeletonCard()),
          SizedBox(height: AppSpacing.lg),
          SkeletonList(count: 4),
        ],
      ),
    );
  }
}
