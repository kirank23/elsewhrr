import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../theme/theme.dart';

/// "By continuing, you agree to our Terms and Privacy policy." Two centred
/// lines, with both documents one tap away.
class LegalLine extends StatefulWidget {
  const LegalLine({super.key});

  @override
  State<LegalLine> createState() => _LegalLineState();
}

class _LegalLineState extends State<LegalLine> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()..onTap = () => context.push(Routes.legalDocument('terms'));
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()..onTap = () => context.push(Routes.legalDocument('privacy'));

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = AppText.caption.copyWith(color: AppColors.royal, fontWeight: FontWeight.w700);
    return Text.rich(
      TextSpan(
        text: 'By continuing, you agree to our\n',
        children: <InlineSpan>[
          TextSpan(text: 'Terms', style: link, recognizer: _terms),
          const TextSpan(text: ' and '),
          TextSpan(text: 'Privacy policy', style: link, recognizer: _privacy),
          const TextSpan(text: '.'),
        ],
      ),
      style: AppText.caption,
      textAlign: TextAlign.center,
    );
  }
}
