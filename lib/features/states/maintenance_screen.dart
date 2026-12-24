import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'state_page.dart';

/// Shown on every route while maintenance mode is on.
class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  bool _checking = false;

  Future<void> _retry() async {
    setState(() => _checking = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _checking = false);
    if (ref.read(demoRepositoryProvider).faults.maintenance) {
      Toast.show(context, 'Still updating. Try again in a few minutes.');
    } else {
      context.go(Routes.explore);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatePage(
      icon: Icons.construction_rounded,
      title: 'We’re making things better',
      sticker: 'Back soon',
      message: 'Elsewhrr is down for a short update. Your bookings and tickets are safe, and hosts can still see their guest lists.',
      actions: <Widget>[AppButton(label: 'Try again', loading: _checking, onPressed: _checking ? null : _retry)],
    );
  }
}
