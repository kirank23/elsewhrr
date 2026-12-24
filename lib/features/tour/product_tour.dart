import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Whether to show the tour: a new account that hasn't seen it, or someone who
/// asked for it again in Help.
final tourDueProvider = StreamProvider<bool>((ref) {
  final ready = ref.watch(sessionProvider.select((s) => s.value != null && !s.value!.needsProfileSetup));
  return ready ? ref.watch(profileRepositoryProvider).watchTourDue() : Stream<bool>.value(false);
});

class _Step {
  const _Step(this.icon, this.title, this.line, {this.tab});

  final IconData icon;
  final String title;
  final String line;

  /// The nav tab to light up.
  final int? tab;
}

/// A short walk past the four tabs and the profile, drawn over Explore. Each
/// step lights up its tab. It can be skipped at any point, and shows once.
class ProductTour extends ConsumerStatefulWidget {
  const ProductTour({super.key, required this.tabKeys});

  final List<GlobalKey> tabKeys;

  @override
  ConsumerState<ProductTour> createState() => _ProductTourState();
}

class _ProductTourState extends ConsumerState<ProductTour> {
  static const List<_Step> _steps = <_Step>[
    _Step(Icons.explore_rounded, 'Find your plan', 'Search by place, day or mood.', tab: 0),
    _Step(Icons.auto_awesome_rounded, 'Let us plan it', 'Answer a few questions, get a full day.', tab: 1),
    _Step(Icons.approval_rounded, 'Collect stamps', 'Finish quests across the city.', tab: 2),
    _Step(Icons.confirmation_number, 'Keep your tickets', 'Bookings and invoices live here.', tab: 3),
    _Step(Icons.storefront_rounded, 'Host your own', 'Open your profile, top right, to become a host.'),
  ];

  int _i = 0;
  Rect? _hole;

  void _done() => ref.read(profileRepositoryProvider).setTourDue(false);

  void _next() => _i == _steps.length - 1 ? _done() : setState(() => _i++);

  /// Finds the lit tab once it has been laid out.
  void _measure() {
    if (!mounted) return;
    final tab = _steps[_i].tab;
    Rect? hole;
    if (tab != null) {
      final box = widget.tabKeys[tab].currentContext?.findRenderObject();
      final me = context.findRenderObject();
      if (box is RenderBox && box.hasSize && me is RenderBox) hole = box.localToGlobal(Offset.zero, ancestor: me) & box.size;
    }
    if (hole != _hole) setState(() => _hole = hole);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final step = _steps[_i];
    final last = _i == _steps.length - 1;
    final still = MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _done(),
      child: BlockSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: LayoutBuilder(
            builder: (context, c) {
              final insets = MediaQuery.paddingOf(context);
              final below = _hole == null ? AppSpacing.navClearance : c.maxHeight - _hole!.top + AppSpacing.xl;
              return Stack(
                children: <Widget>[
                  // Taps anywhere outside the card move on.
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: _next,
                      child: CustomPaint(painter: _Scrim(_hole)),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.page,
                    right: AppSpacing.page,
                    top: insets.top + AppSpacing.md,
                    bottom: math.max(below, insets.bottom + AppSpacing.md),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: AnimatedSwitcher(
                          duration: still ? Duration.zero : AppDurations.state,
                          child: SingleChildScrollView(key: ValueKey<int>(_i), child: _card(step, last)),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _card(_Step step, bool last) => Padding(
        // Room for the card's hard shadow.
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: AppCard(
          pop: true,
          child: Semantics(
            container: true,
            liveRegion: true,
            explicitChildNodes: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconTile(step.icon, size: 56),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(step.title, style: AppText.h3),
                          Text(step.line, style: AppText.small),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Semantics(
                        label: 'Step ${_i + 1} of ${_steps.length}',
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          children: <Widget>[
                            for (var i = 0; i < _steps.length; i++)
                              Container(
                                width: i == _i ? 18 : 7,
                                height: 7,
                                decoration: BoxDecoration(color: i == _i ? AppColors.ink : AppColors.line, borderRadius: AppRadii.pillR),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (!last) AppButton.ghost(label: 'Skip', onPressed: _done),
                    const SizedBox(width: AppSpacing.xs),
                    AppButton(
                      label: last ? 'Start' : 'Next',
                      variant: AppButtonVariant.sun,
                      expand: false,
                      onPressed: _next,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

/// Dims the page except for the lit tab.
class _Scrim extends CustomPainter {
  const _Scrim(this.hole);

  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h == null) {
      canvas.drawPath(page, Paint()..color = AppColors.scrim);
      return;
    }
    final lit = RRect.fromRectAndRadius(h.inflate(AppSpacing.xs), Radius.circular(h.height));
    canvas
      ..drawPath(Path.combine(PathOperation.difference, page, Path()..addRRect(lit)), Paint()..color = AppColors.scrim)
      ..drawRRect(
        lit,
        Paint()
          ..color = AppColors.sun
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  @override
  bool shouldRepaint(_Scrim old) => old.hole != hole;
}
