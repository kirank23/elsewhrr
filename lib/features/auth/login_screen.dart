import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/phone_input_formatter.dart';
import '../../core/validators.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'legal_line.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.reason, this.from});

  /// Set when a visitor tried something that needs an account.
  final SignInReason? reason;

  /// The page to open afterwards; null returns to the screen below.
  final String? from;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const EdgeInsets _buttonInset = EdgeInsets.symmetric(horizontal: AppSpacing.xxl);

  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  OtpChannel? _sending;
  SocialProvider? _social;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _busy => _sending != null || _social != null;

  /// Opened on top of the page the visitor was on, so return to it after.
  bool get _returning => widget.reason != null && context.canPop();

  Future<void> _send(OtpChannel channel) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _sending = channel);
    final r = await ref.read(authRepositoryProvider).sendOtp(_phone.text, channel);
    if (!mounted) return;
    setState(() => _sending = null);
    final failure = r.failureOrNull;
    if (failure != null) return Toast.show(context, failure.message, kind: ToastKind.error);
    final returning = _returning;
    final ok = await context.push<bool>(Routes.otp(r.valueOrNull!.phoneE164, returning: returning, reason: widget.reason));
    if (mounted && returning && (ok ?? false)) finishSignIn(context, from: widget.from);
  }

  Future<void> _signIn(SocialProvider p) async {
    setState(() => _social = p);
    final r = await ref.read(authRepositoryProvider).signInWith(p);
    if (!mounted) return;
    setState(() => _social = null);
    final failure = r.failureOrNull;
    if (failure != null) return Toast.show(context, failure.message, kind: ToastKind.error);
    if (!_returning) return; // The router moves on by itself.
    if (r.valueOrNull!.needsProfileSetup) await context.push<bool>(Routes.setupFor(widget.reason));
    if (mounted) finishSignIn(context, from: widget.from);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    // The phone's Back goes to Welcome, not out of the app, when Login is the
    // first screen (as it is after Become a host).
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.welcome);
      },
      child: AppScaffold(
        topBar: const TopBar(title: 'Log in or sign up', plain: true, fallbackRoute: Routes.welcome),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.xxl),
          child: ContentWidth(
            maxWidth: 480,
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const HighlightText('Welcome to Elsewhrr', highlight: 'Elsewhrr'),
                    const SizedBox(height: AppSpacing.sm),
                    if (widget.reason case final reason?) ...<Widget>[Text(reason.prompt, style: AppText.title), const SizedBox(height: AppSpacing.xs)],
                    const Text('We’ll send a 6-digit code to your phone.', style: AppText.bodyMuted),
                    const SizedBox(height: AppSpacing.xxl),
                    AppTextField(
                      label: l.phoneLabel,
                      controller: _phone,
                      hint: '98200 12345',
                      prefixText: '+91  ',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.telephoneNumberNational],
                      inputFormatters: const <TextInputFormatter>[PhoneInputFormatter()],
                      validator: Validators.phone,
                      onSubmitted: (_) => _send(OtpChannel.whatsapp),
                      autofocus: true,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Padding(
                      padding: _buttonInset,
                      child: AppButton(
                        label: l.continueWithWhatsapp,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.sun,
                        loading: _sending == OtpChannel.whatsapp,
                        onPressed: _busy ? null : () => _send(OtpChannel.whatsapp),
                      ),
                    ),
                    if (smsCodesEnabled) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Padding(
                        padding: _buttonInset,
                        child: AppButton.secondary(
                          label: l.continueWithSms,
                          size: AppButtonSize.small,
                          loading: _sending == OtpChannel.sms,
                          onPressed: _busy ? null : () => _send(OtpChannel.sms),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    const Row(
                      children: <Widget>[
                        Expanded(child: Divider(color: AppColors.divider)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Text('or', style: AppText.smallMuted),
                        ),
                        Expanded(child: Divider(color: AppColors.divider)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Padding(
                      padding: _buttonInset,
                      child: AppButton.secondary(
                        label: 'Continue with Google',
                        leading: SvgPicture.asset('assets/brand/google-g.svg', width: AppSizes.iconMd, height: AppSizes.iconMd),
                        size: AppButtonSize.small,
                        loading: _social == SocialProvider.google,
                        onPressed: _busy ? null : () => _signIn(SocialProvider.google),
                      ),
                    ),
                    if (isIos) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Padding(
                        padding: _buttonInset,
                        child: AppButton.secondary(
                          label: 'Continue with Apple',
                          size: AppButtonSize.small,
                          loading: _social == SocialProvider.apple,
                          onPressed: _busy ? null : () => _signIn(SocialProvider.apple),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    const InfoNote('Demo: any Indian mobile number works. The code is 123456.', icon: Icons.lightbulb_outline_rounded),
                    const SizedBox(height: AppSpacing.lg),
                    const LegalLine(),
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
