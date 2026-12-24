import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// The invite code as a fairground ticket: scalloped ends, a tear-off side with
/// the Elsewhrr name running up it, and the code in the middle. Tap to copy.
class InviteTicket extends StatefulWidget {
  const InviteTicket({super.key, required this.code, required this.reward});

  final String code;

  /// What a friend gets, formatted: "₹200".
  final String reward;

  @override
  State<InviteTicket> createState() => _InviteTicketState();
}

class _InviteTicketState extends State<InviteTicket> {
  static const double _side = 60;

  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    Toast.show(context, 'Code copied', kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context) {
    const star = Icon(Icons.star_rounded, size: 14, color: AppColors.ink);
    return Semantics(
      button: true,
      label: 'Invite code ${widget.code}. Tap to copy',
      excludeSemantics: true,
      onTap: _copy,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Transform.rotate(
          angle: AppTilt.radians(-1.5),
          child: Pressable(
            onTap: _copy,
            builder: (context, pressed) => CustomPaint(
              painter: _FairTicketPainter(side: _side, pop: pressed ? 1.5 : 5),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 172),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(
                        width: _side,
                        child: Center(child: RotatedBox(quarterTurns: 3, child: BrandLogo(BrandMark.wordmarkWhite, height: 32, semanticLabel: null))),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: AppSpacing.sm,
                                  children: <Widget>[
                                    star,
                                    Text('ADMIT ONE FRIEND', style: AppText.overline),
                                    star,
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(widget.code, style: AppText.display.copyWith(letterSpacing: 2), maxLines: 1),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text('Good for ${widget.reward} in credits', style: AppText.small, textAlign: TextAlign.center),
                              const SizedBox(height: AppSpacing.md),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs + 2),
                                decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.pillR),
                                child: Text(_copied ? 'Copied!' : 'Copy code', style: AppText.chip.copyWith(color: AppColors.onInk)),
                              ),
                            ],
                          ),
                        ),
                      ),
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
}

class _FairTicketPainter extends CustomPainter {
  const _FairTicketPainter({required this.side, required this.pop});

  final double side;

  /// How far the hard shadow drops.
  final double pop;

  static const double _bite = 6;

  Path _shape(Size size) {
    final rect = (Offset.zero & size).deflate(AppSizes.outline / 2);
    // Whole bites, evenly spread, whatever the height.
    final n = (rect.height / (_bite * 2.9)).floor();
    final step = rect.height / n;
    final bites = Path();
    for (var i = 0; i < n; i++) {
      final y = rect.top + step * (i + 0.5);
      bites
        ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: _bite))
        ..addOval(Rect.fromCircle(center: Offset(rect.right, y), radius: _bite));
    }
    // Two bigger ones where the side tears off.
    for (final y in <double>[rect.top, rect.bottom]) {
      bites.addOval(Rect.fromCircle(center: Offset(side, y), radius: _bite * 1.5));
    }
    return Path.combine(PathOperation.difference, Path()..addRect(rect), bites);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shape = _shape(size);
    final line = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.outline;
    canvas
      ..drawPath(shape.shift(Offset(0, pop)), Paint()..color = AppColors.ink)
      ..drawPath(shape, Paint()..color = AppColors.sun)
      ..save()
      ..clipPath(shape)
      ..drawRect(Rect.fromLTWH(0, 0, side, size.height), Paint()..color = AppColors.royal)
      ..restore()
      ..drawPath(shape, line);
    // The tear line.
    for (var y = _bite * 2.4; y < size.height - _bite * 2; y += 11) {
      canvas.drawLine(Offset(side, y), Offset(side, y + 6), line);
    }
    // A printed border inside the main part.
    canvas.drawRRect(
      RRect.fromLTRBR(side + 9, 9, size.width - 14, size.height - 9, const Radius.circular(AppRadii.xs)),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_FairTicketPainter old) => old.side != side || old.pop != pop;
}
