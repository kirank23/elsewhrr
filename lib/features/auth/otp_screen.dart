import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.phone, this.returning = false, this.reason});

  final String? phone;

  /// Sign-in was asked for mid-browse: hand the result back to Login, which
  /// returns the user to where they were.
  final bool returning;

  /// What the visitor was doing. Passed on to Profile setup.
  final SignInReason? reason;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _field = GlobalKey<OtpFieldState>();
  Timer? _timer;
  DateTime? _resendAt;
  String? _error;
  bool _verifying = false;
  bool _resending = false;
  bool _locked = false;

  String get _phone => widget.phone ?? '';

  @override
  void initState() {
    super.initState();
    _resendAt = ref.read(clockProvider).now().add(const Duration(seconds: 30));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _secondsLeft {
    final at = _resendAt;
    if (at == null) return 0;
    final s = at.difference(ref.read(clockProvider).now()).inSeconds;
    return s < 0 ? 0 : s + 1;
  }

  String get _pretty {
    final digits = _phone.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > 10 ? digits.substring(digits.length - 10) : digits;
    if (local.length != 10) return _phone;
    return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
  }

  Future<void> _verify(String code) async {
    if (_verifying || _locked) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    final r = await ref.read(authRepositoryProvider).verifyOtp(_phone, code, resumeHosting: !widget.returning || widget.reason == SignInReason.host);
    if (!mounted) return;
    setState(() => _verifying = false);
    final f = r.failureOrNull;
    if (f != null) {
      setState(() {
        _error = f.message;
        _locked = f.code == 'otp_locked';
      });
      _field.currentState?.clear();
      return;
    }
    // The router moves on by itself: Profile setup (new), or Home / the deep
    // linked page (returning).
    if (!widget.returning) return;
    if (r.valueOrNull!.needsProfileSetup) await context.push<bool>(Routes.setupFor(widget.reason));
    if (mounted) context.pop(true);
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    final r = await ref.read(authRepositoryProvider).sendOtp(_phone, smsCodesEnabled ? OtpChannel.sms : OtpChannel.whatsapp);
    if (!mounted) return;
    setState(() => _resending = false);
    r.fold((c) {
      setState(() {
        _resendAt = c.resendAvailableAt;
        _locked = false;
        _error = null;
      });
      Toast.show(context, smsCodesEnabled ? 'New code sent by SMS' : 'New code sent on WhatsApp', kind: ToastKind.success);
    }, (f) => setState(() => _error = f.message));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = _secondsLeft;
    return AppScaffold(
      topBar: const TopBar(fallbackRoute: Routes.login),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.xxl),
        child: ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              HighlightText(l.otpTitle),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(l.otpSentTo(_pretty), style: AppText.bodyMuted),
                  AppButton.ghost(label: 'Change', onPressed: () => context.pop()),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              OtpField(key: _field, onCompleted: _verify, hasError: _error != null, enabled: !_verifying && !_locked),
              AnimatedSize(
                duration: AppDurations.state,
                child: _error == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            _error!,
                            style: AppText.small.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(label: l.verify, loading: _verifying, onPressed: _locked ? null : () => _field.currentState?.submit()),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: left > 0
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Sticker(l.resendIn(left), color: AppColors.sky, icon: Icons.timer_rounded),
                      )
                    : AppButton.ghost(label: l.resend, loading: _resending, onPressed: _resend),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text('Demo code: 123456', style: AppText.caption, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
