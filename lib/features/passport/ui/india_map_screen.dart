import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../app/sign_in.dart';
import '../../../core/result.dart';
import '../../../data/providers.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_progress.dart';
import '../passport_providers.dart';

/// Cities as hexagons in roughly their place on the map of India. Shown only
/// while `passport_india_view` is on.
class IndiaMapView extends ConsumerWidget {
  const IndiaMapView({super.key, required this.passport, required this.onMumbai});

  final CityPassport passport;
  final VoidCallback onMumbai;

  static const String open = 'Mumbai';

  /// Name, column and row. Odd rows sit half a tile to the right.
  static const List<(String, int, int)> cities = <(String, int, int)>[
    ('Delhi', 2, 0),
    ('Jaipur', 1, 1),
    ('Lucknow', 2, 1),
    ('Ahmedabad', 1, 2),
    ('Indore', 2, 2),
    ('Kolkata', 4, 2),
    (open, 0, 3),
    ('Pune', 1, 3),
    ('Hyderabad', 2, 3),
    ('Goa', 1, 4),
    ('Bengaluru', 2, 4),
    ('Chennai', 3, 4),
    ('Kochi', 1, 5),
  ];

  static const int _columns = 5;
  static const int _rows = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gold = passport.goldCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          color: AppColors.skyLight,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / (_columns + 0.5);
                  final h = w / math.sqrt(3) * 2;
                  return SizedBox(
                    height: h * (0.75 * (_rows - 1) + 1),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        // Mumbai last, because it is bigger and sits on top.
                        for (final (name, col, row) in <(String, int, int)>[...cities.where((x) => x.$1 != open), ...cities.where((x) => x.$1 == open)])
                          Positioned(
                            left: (col + (row.isOdd ? 0.5 : 0)) * w,
                            top: row * h * 0.75,
                            width: w,
                            height: h,
                            child: name == open ? _Tile(name: name, line: '$gold gold', open: true, onTap: onMumbai) : _Tile(name: name, line: 'soon'),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          pop: true,
          onTap: onMumbai,
          semanticLabel: '$open, $gold of ${passport.areaCount} areas gold. Open the map',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('$open · $gold of ${passport.areaCount} areas gold', style: AppText.title),
              const SizedBox(height: AppSpacing.sm),
              ProgressBar(value: passport.areaCount == 0 ? 0 : gold / passport.areaCount),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _Vote(),
      ],
    );
  }
}

class _Vote extends ConsumerWidget {
  const _Vote();

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref, SignInReason.account) || !context.mounted) return;
    final city = await BottomSheetX.show<String>(
      context,
      title: 'Which city should be next?',
      overNav: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final (name, _, _) in IndiaMapView.cities)
              if (name != IndiaMapView.open) SettingsRow(title: name, onTap: () => Navigator.of(context).pop(name)),
          ],
        ),
      ),
    );
    if (city == null || !context.mounted) return;
    try {
      await ref.read(passportRepositoryProvider).voteForCity(city);
      if (context.mounted) Toast.show(context, 'Thanks! You voted for $city.', kind: ToastKind.success);
    } on AppFailure catch (f) {
      if (context.mounted) Toast.show(context, f.message, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(cityVoteProvider).value;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Which city should be next?', style: AppText.title),
          if (mine != null) Text('You voted for $mine.', style: AppText.smallMuted),
          const SizedBox(height: AppSpacing.md),
          AppButton.secondary(label: mine == null ? 'Vote' : 'Change vote', onPressed: () => _pick(context, ref)),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.name, required this.line, this.open = false, this.onTap});

  final String name;
  final String line;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: open,
    label: open ? '$name, $line. Open the map' : '$name: coming later',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: Transform.scale(
        scale: open ? 1.25 : 0.94,
        child: CustomPaint(
          painter: _HexPainter(open ? AppColors.sun : AppColors.mapSoon, open ? AppColors.ink : AppColors.locked),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      name,
                      style: AppText.caption.copyWith(fontWeight: FontWeight.w800, color: open ? AppColors.ink : AppColors.muted),
                    ),
                    Text(line, style: AppText.caption.copyWith(color: open ? AppColors.ink : AppColors.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HexPainter extends CustomPainter {
  const _HexPainter(this.fill, this.line);

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 4)
      ..lineTo(w, h * 3 / 4)
      ..lineTo(w / 2, h)
      ..lineTo(0, h * 3 / 4)
      ..lineTo(0, h / 4)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.outline
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_HexPainter old) => old.fill != fill || old.line != line;
}
