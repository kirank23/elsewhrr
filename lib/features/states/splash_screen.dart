import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/theme.dart';
import '../../widgets/brand_logo.dart';

/// Shown while the app loads its data, before the router exists. The native
/// launch screens are plain sky, so this reads as one screen: the ticket pops
/// in, lifts, and the name rises under it to form the stacked logo, which then
/// stays until the app is ready.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onIntroDone});

  /// Called once, when the logo has settled.
  final VoidCallback? onIntroDone;

  static const Duration intro = Duration(milliseconds: 1400);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const double _height = 200;

  /// Where the stacked logo file divides into ticket (above) and name (below).
  static const double _split = 0.6;

  /// How far down the ticket starts, so that it pops in at the screen's centre.
  static const double _drop = _height * 0.21;

  late final AnimationController _c = AnimationController(vsync: this, duration: SplashScreen.intro)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onIntroDone?.call();
    });
  late final Animation<double> _fade = _part(0, 0.12, Curves.linear);
  late final Animation<double> _pop = _part(0, 0.4, Curves.easeOutBack);
  late final Animation<double> _lift = _part(0.4, 0.72, Curves.easeInOutCubic);
  late final Animation<double> _name = _part(0.5, 0.85, AppDurations.enter);
  bool _started = false;

  Animation<double> _part(double begin, double end, Curve curve) => CurvedAnimation(
    parent: _c,
    curve: Interval(begin, end, curve: curve),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_start(reduceMotion: MediaQuery.disableAnimationsOf(context)));
  }

  Future<void> _start({required bool reduceMotion}) async {
    // Parse the logo first, so the intro never plays over an empty screen.
    try {
      await SvgAssetLoader(BrandMark.stacked.asset).loadBytes(context);
    } on Object catch (e) {
      debugPrint('Splash logo: $e');
    }
    if (!mounted) return;
    if (reduceMotion) {
      _c.value = 1;
    } else {
      unawaited(_c.forward());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const logo = BrandLogo(BrandMark.stacked, height: _height, semanticLabel: null);
    const ticket = ClipRect(
      child: Align(alignment: Alignment.topCenter, heightFactor: _split, child: logo),
    );
    const name = Align(alignment: Alignment.bottomCenter, heightFactor: 1 - _split, child: logo);
    return ColoredBox(
      color: AppColors.sky,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: FittedBox(
            child: Semantics(
              label: 'Elsewhrr',
              image: true,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Transform.translate(
                      offset: Offset(0, _drop * (1 - _lift.value)),
                      child: Transform.rotate(
                        angle: -0.6 * (1 - _pop.value),
                        child: Transform.scale(
                          scale: 0.3 + 0.7 * _pop.value,
                          child: Opacity(opacity: _fade.value, child: ticket),
                        ),
                      ),
                    ),
                    ClipRect(
                      child: FractionalTranslation(
                        translation: Offset(0, 1 - _name.value),
                        child: const ClipRect(child: name),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The splash as a whole app, for `runApp` before anything else is ready.
class SplashApp extends StatelessWidget {
  const SplashApp({super.key, this.onIntroDone});

  final VoidCallback? onIntroDone;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elsewhrr',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(onIntroDone: onIntroDone),
    );
  }
}
