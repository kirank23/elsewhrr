import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Friend codes are profile links, so any QR app can open them too.
abstract final class FriendCode {
  static const String prefix = 'elsewhrr://friend/';

  static String of(String username) => '$prefix$username';

  /// The username in a scanned code, or null when it isn't a friend code.
  static String? username(String raw) => raw.startsWith(prefix) && raw.length > prefix.length ? raw.substring(prefix.length) : null;
}

/// Your friend pass. Pops true to scan someone else's instead.
class MyQrSheet extends StatelessWidget {
  const MyQrSheet({super.key, required this.me});

  final Profile me;

  Future<void> _share(BuildContext context) async {
    try {
      await SharePlus.instance.share(ShareParams(text: 'Add me on Elsewhrr: @${me.username}\n${FriendCode.of(me.username)}'));
    } on Object {
      if (context.mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.xxl),
      child: Column(
        children: <Widget>[
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: still ? Duration.zero : const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            // Dealt onto the table like a card.
            builder: (_, k, card) => Transform.translate(
              offset: Offset(0, 90 * (1 - k)),
              child: Transform.rotate(angle: 0.16 * (1 - k), child: card),
            ),
            child: QrCard(
              data: FriendCode.of(me.username),
              title: me.fullName,
              caption: '@${me.username} · scan to add me',
              tag: 'Friend pass',
              color: AppColors.lilac,
              centre: Avatar(name: me.fullName, url: me.avatarUrl, size: QrCard.centreSize),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton.secondary(
                  label: 'Scan',
                  leading: const MovingIcon(Icons.qr_code_scanner_rounded),
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(label: 'Share', icon: Icons.ios_share_rounded, variant: AppButtonVariant.sun, onPressed: () => _share(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What the scanner sheet was closed with.
typedef ScanResult = ({String? code, bool showMine});

/// Camera view that returns the first QR code it sees.
class FriendScannerSheet extends StatefulWidget {
  const FriendScannerSheet({super.key, this.camera});

  /// Replaces the camera in tests.
  final Widget? camera;

  @override
  State<FriendScannerSheet> createState() => _FriendScannerSheetState();
}

class _FriendScannerSheetState extends State<FriendScannerSheet> {
  bool _done = false;

  void _found(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || _done) return;
    _done = true;
    Navigator.of(context).pop<ScanResult>((code: code, showMine: false));
  }

  static Widget _noCamera(BuildContext context, Object error) => const ColoredBox(
    color: AppColors.ink,
    child: Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.huge),
        child: Text(
          'Camera unavailable. Search by username instead.',
          style: TextStyle(color: AppColors.onInk),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const HighlightText('Scan a friend', highlight: 'friend', highlighted: true, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          const Text('Point at the friend pass on their phone.', style: AppText.bodyMuted, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: const BoxDecoration(borderRadius: AppRadii.cardR, boxShadow: AppShadows.popLarge),
                  child: ClipRRect(
                    borderRadius: AppRadii.cardR,
                    child: SceneClock(
                      builder: (context, clock) => CustomPaint(
                        foregroundPainter: _Viewfinder(clock),
                        child: widget.camera ?? MobileScanner(onDetect: _found, errorBuilder: _noCamera),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Show my QR',
            variant: AppButtonVariant.sun,
            leading: const MovingIcon(Icons.qr_code_2_rounded),
            onPressed: () => Navigator.of(context).pop<ScanResult>((code: null, showMine: true)),
          ),
        ],
      ),
    );
  }
}

/// Marigold corners that breathe, and a light sweeping up and down.
class _Viewfinder extends CustomPainter {
  _Viewfinder(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final inset = size.width * 0.13 - 4 * math.sin(t * 4 * math.pi * 2);
    final frame = Rect.fromLTRB(inset, inset, size.width - inset, size.height - inset);
    final hole = RRect.fromRectAndRadius(frame, const Radius.circular(20));
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(hole),
      Paint()..color = AppColors.ink.withValues(alpha: 0.45),
    );
    final outline = Path()..addRRect(hole);
    final arm = size.width * 0.15;
    canvas.save();
    // Only the corners of the frame.
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(8))
        ..addRect(Rect.fromLTRB(frame.left + arm, -8, frame.right - arm, size.height + 8))
        ..addRect(Rect.fromLTRB(-8, frame.top + arm, size.width + 8, frame.bottom - arm)),
    );
    for (final (w, color) in const <(double, Color)>[(11, AppColors.ink), (6, AppColors.sun)]) {
      canvas.drawPath(
        outline,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
    canvas.restore();

    final y = frame.center.dy - math.cos(t * 3 * math.pi * 2) * frame.height * 0.42;
    final down = math.sin(t * 3 * math.pi * 2);
    final trail = Rect.fromLTRB(frame.left + 8, down >= 0 ? y - 44 * down : y, frame.right - 8, down >= 0 ? y : y - 44 * down);
    canvas
      ..save()
      ..clipRRect(hole)
      ..drawRect(
        trail,
        Paint()
          ..shader = LinearGradient(
            begin: down >= 0 ? Alignment.bottomCenter : Alignment.topCenter,
            end: down >= 0 ? Alignment.topCenter : Alignment.bottomCenter,
            colors: <Color>[AppColors.coral.withValues(alpha: 0.55), AppColors.coral.withValues(alpha: 0)],
          ).createShader(trail.height < 1 ? trail.inflate(1) : trail),
      )
      ..drawLine(
        Offset(frame.left + 8, y),
        Offset(frame.right - 8, y),
        Paint()
          ..color = AppColors.coral
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Viewfinder old) => old.clock != clock;
}
