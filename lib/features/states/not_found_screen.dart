import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../widgets/widgets.dart';
import 'state_page.dart';

/// Unknown routes and broken deep links.
class NotFoundScreen extends ConsumerWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatePage(
      icon: Icons.wrong_location_outlined,
      title: 'This trail goes nowhere',
      message: 'The page you’re looking for has moved or never existed. Let’s get you back to exploring.',
      actions: <Widget>[
        AppButton(label: 'Back to Explore', onPressed: () => context.go(Routes.explore)),
        AppButton.secondary(label: 'Get help', onPressed: () => context.go(Routes.help)),
      ],
    );
  }
}
