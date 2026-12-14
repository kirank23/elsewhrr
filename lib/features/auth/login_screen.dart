import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/validators.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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

  Future<void> _send(OtpChannel channel) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _sending = channel);
    final r = await ref.read(authRepositoryProvider).sendOtp(_phone.text, channel);
    if (!mounted) return;
    setState(() => _sending = null);
    r.fold((c) => context.push(Routes.otp(c.phoneE164)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _signIn(SocialProvider p) async {
    setState(() => _social = p);
    final r = await ref.read(authRepositoryProvider).signInWith(p);
    if (!mounted) return;
    setState(() => _social = null);
    r.fold((_) => context.go(Routes.explore), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    return AppScaffold(
      topBar: const TopBar(fallbackRoute: Routes.welcome),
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
                  Semantics(header: true, child: const Text('Log in or sign up', style: AppText.h1)),
                  const SizedBox(height: AppSpacing.sm),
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
                    inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')), LengthLimitingTextInputFormatter(14)],
                    validator: Validators.phone,
                    onSubmitted: (_) => _send(OtpChannel.whatsapp),
                    autofocus: true,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: l.continueWithWhatsapp,
                    icon: Icons.chat_rounded,
                    loading: _sending == OtpChannel.whatsapp,
                    onPressed: _busy ? null : () => _send(OtpChannel.whatsapp),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(
                    label: l.continueWithSms,
                    icon: Icons.sms_rounded,
                    loading: _sending == OtpChannel.sms,
                    onPressed: _busy ? null : () => _send(OtpChannel.sms),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const Row(
                    children: <Widget>[
                      Expanded(child: Divider(color: AppColors.line)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: Text('or', style: AppText.smallMuted),
                      ),
                      Expanded(child: Divider(color: AppColors.line)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppButton.secondary(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata_rounded,
                    loading: _social == SocialProvider.google,
                    onPressed: _busy ? null : () => _signIn(SocialProvider.google),
                  ),
                  if (isIos) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    AppButton.secondary(
                      label: 'Continue with Apple',
                      icon: Icons.apple_rounded,
                      loading: _social == SocialProvider.apple,
                      onPressed: _busy ? null : () => _signIn(SocialProvider.apple),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  const AppCard(
                    color: AppColors.skyLight,
                    shadow: false,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.lightbulb_outline_rounded, color: AppColors.ink),
                        SizedBox(width: AppSpacing.md),
                        Expanded(child: Text('Demo: any Indian mobile number works. The code is 123456.', style: AppText.small)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      const Text('By continuing you agree to our ', style: AppText.caption),
                      InkWell(
                        onTap: () => context.push(Routes.legalDocument('terms')),
                        child: Text(
                          'Terms',
                          style: AppText.caption.copyWith(color: AppColors.link, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Text(' and ', style: AppText.caption),
                      InkWell(
                        onTap: () => context.push(Routes.legalDocument('privacy')),
                        child: Text(
                          'Privacy policy',
                          style: AppText.caption.copyWith(color: AppColors.link, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
