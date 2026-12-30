import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/motion/motion_settings.dart';
import '../theme/theme.dart';
import 'experience_image.dart';

/// One picture of a listing: a photo, or the nth version of our drawing.
typedef ReelPicture = ({String url, int variant});

/// How many pictures a card goes through.
const int reelCount = 3;

/// The listing's real photos, up to [most]. Fewer than [reelCount] are made up
/// with our drawings of that kind of experience, each one different.
List<ReelPicture> reelPictures(Iterable<String> urls, {int most = reelCount}) {
  final real = urls.where(ExperienceImage.hasPhoto).take(most).toList();
  return <ReelPicture>[for (final url in real) (url: url, variant: 0), for (var i = 0; i < reelCount - real.length; i++) (url: '', variant: i)];
}

/// Moves on to the next picture each time [dwell] fills up. Waits while the
/// widget is off screen, and never starts with reduced motion.
mixin ReelAutoplay<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  static const Duration perPicture = Duration(seconds: 3);
  static const Duration _look = Duration(seconds: 1);

  late final AnimationController dwell = AnimationController(vsync: this, duration: perPicture)
    ..addStatusListener((s) {
      if (s != AnimationStatus.completed || !mounted) return;
      if (_onScreen) {
        nextPicture();
        playReel();
      } else {
        _wait(_look);
      }
    });
  Timer? _timer;
  bool _started = false;

  /// Before the first picture starts, so cards side by side don't all turn at once.
  Duration get reelDelay => Duration.zero;
  bool get reelHasMore;
  void nextPicture();

  bool get reelMoves => reelHasMore && !MotionSettings.instance.reduceMotion && !MediaQuery.disableAnimationsOf(context);

  /// The middle of it is inside the screen.
  bool get _onScreen {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    return (Offset.zero & MediaQuery.sizeOf(context)).contains(box.localToGlobal(box.size.center(Offset.zero)));
  }

  void _wait(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, () {
      if (!mounted) return;
      _onScreen ? playReel() : _wait(_look);
    });
  }

  /// Gives the current picture its full time from now.
  void playReel() {
    _timer?.cancel();
    if (reelMoves) unawaited(dwell.forward(from: 0));
  }

  void holdReel() {
    _timer?.cancel();
    dwell.stop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!reelMoves) {
      holdReel();
      dwell.value = 0;
      _started = false;
    } else if (!_started) {
      _started = true;
      _wait(reelDelay);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    dwell.dispose();
    super.dispose();
  }
}

/// A card's picture: three that slide on by themselves, with a bar along the
/// bottom that fills up before each change. Fills the space it is given.
class PhotoReel extends StatefulWidget {
  const PhotoReel({
    super.key,
    required this.urls,
    required this.categoryId,
    required this.alt,
    this.heroTag,
    this.borderRadius = BorderRadius.zero,
    this.cacheWidth = 600,
  });

  /// The listing's photos, the cover first.
  final List<String> urls;
  final String categoryId;
  final String alt;
  final Object? heroTag;
  final BorderRadius borderRadius;
  final int cacheWidth;

  @override
  State<PhotoReel> createState() => _PhotoReelState();
}

class _PhotoReelState extends State<PhotoReel> with SingleTickerProviderStateMixin, ReelAutoplay {
  late List<ReelPicture> _pictures = reelPictures(widget.urls);
  int _index = 0;

  @override
  bool get reelHasMore => _pictures.length > 1;

  @override
  Duration get reelDelay => Duration(milliseconds: 250 * (widget.alt.codeUnits.fold(0, (a, b) => a + b) % 6));

  @override
  void nextPicture() => setState(() => _index = (_index + 1) % _pictures.length);

  @override
  void playReel() {
    super.playReel();
    // Fetched while this one shows, so the next slides in ready.
    final next = _pictures[(_index + 1) % _pictures.length].url;
    if (reelMoves && next.startsWith('http')) {
      unawaited(precacheImage(ResizeImage.resizeIfNeeded(widget.cacheWidth, null, CachedNetworkImageProvider(next)), context, onError: (_, _) {}));
    }
  }

  @override
  void didUpdateWidget(PhotoReel old) {
    super.didUpdateWidget(old);
    _pictures = reelPictures(widget.urls);
    if (_index >= _pictures.length) _index = 0;
  }

  @override
  Widget build(BuildContext context) {
    final p = _pictures[_index];
    final current = ValueKey<int>(_index);
    Widget pictures = ClipRRect(
      borderRadius: widget.borderRadius,
      child: AnimatedSwitcher(
        duration: AppDurations.camera,
        layoutBuilder: (child, old) => Stack(fit: StackFit.expand, children: <Widget>[...old, ?child]),
        // The new one comes in from the right and pushes the old one out.
        transitionBuilder: (child, a) => SlideTransition(
          position: Tween<Offset>(
            begin: Offset(child.key == current ? 1 : -1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeInOutCubic)),
          child: child,
        ),
        child: ExperienceImage(
          key: current,
          url: p.url,
          variant: p.variant,
          categoryId: widget.categoryId,
          alt: widget.alt,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: widget.cacheWidth,
        ),
      ),
    );
    if (widget.heroTag case final tag?) pictures = Hero(tag: tag, child: pictures);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        pictures,
        if (reelMoves)
          Positioned(
            left: 0,
            right: 0,
            bottom: 5,
            child: Center(
              child: ReelBars(count: _pictures.length, index: _index, progress: dwell),
            ),
          ),
      ],
    );
  }
}

/// A dot for each picture; the current one is a bar that fills up.
class ReelBars extends StatelessWidget {
  const ReelBars({super.key, required this.count, required this.index, required this.progress, this.thick = 4});

  final int count;
  final int index;
  final Animation<double> progress;
  final double thick;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(size: Size(thick * 6 + (count - 1) * thick * 2.25, thick), painter: _BarsPainter(count, index, thick, progress)),
      ),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.count, this.index, this.thick, this.progress) : super(repaint: progress);

  final int count;
  final int index;
  final double thick;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Paint()..color = AppColors.ink.withValues(alpha: 0.45);
    final fill = Paint()..color = AppColors.surface;
    final radius = Radius.circular(thick / 2);
    var x = 0.0;
    for (var i = 0; i < count; i++) {
      final w = i == index ? thick * 6 : thick;
      final bar = RRect.fromLTRBR(x, 0, x + w, thick, radius);
      canvas.drawRRect(bar.inflate(1), track);
      if (i == index) {
        canvas.drawRRect(RRect.fromLTRBR(x, 0, x + thick + (w - thick) * progress.value, thick, radius), fill);
      } else {
        canvas.drawRRect(bar, Paint()..color = AppColors.surface.withValues(alpha: 0.7));
      }
      x += w + thick * 1.25;
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.index != index || old.count != count || old.progress != progress;
}
