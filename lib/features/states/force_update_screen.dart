import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/app_info.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'state_page.dart';

/// Shown when this version is too old to use. In the demo, "Update now"
/// simulates installing the update and clears the flag.
class ForceUpdateScreen extends ConsumerStatefulWidget {
  const ForceUpdateScreen({super.key});

  @override
  ConsumerState<ForceUpdateScreen> createState() => _ForceUpdateScreenState();
}

class _ForceUpdateScreenState extends ConsumerState<ForceUpdateScreen> {
  bool _updating = false;

  Future<void> _update() async {
    setState(() => _updating = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final demo = ref.read(demoRepositoryProvider);
    await demo.setFaults(demo.faults.copyWith(forceUpdate: false));
    if (!mounted) return;
    Toast.show(context, 'Updated. You’re on the latest version.', kind: ToastKind.success);
    context.go(Routes.explore);
  }

  @override
  Widget build(BuildContext context) {
    return StatePage(
      icon: Icons.system_update_rounded,
      title: 'Time to update',
      sticker: 'New version',
      message: 'This version of Elsewhrr is no longer supported. Update to keep booking, paying and checking in safely.',
      actions: <Widget>[AppButton(label: _updating ? 'Updating…' : 'Update now', loading: _updating, onPressed: _updating ? null : _update)],
      footer: const Text('You have version ${AppInfo.version} (${AppInfo.build})', style: AppText.caption, textAlign: TextAlign.center),
    );
  }
}
