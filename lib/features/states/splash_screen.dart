import 'package:flutter/material.dart';

import '../../theme/theme.dart';
import '../../widgets/brand_logo.dart';

/// Shown while the app loads its data, before the router exists. The stacked
/// logo sits centred on the sky colour the native launch screens also use, so
/// the switch from the native screen is seamless.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.sky,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: FittedBox(child: BrandLogo(BrandMark.stacked, height: 200)),
        ),
      ),
    );
  }
}

/// The splash as a whole app, for `runApp` before anything else is ready.
class SplashApp extends StatelessWidget {
  const SplashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Elsewhrr', debugShowCheckedModeBanner: false, home: SplashScreen());
  }
}
