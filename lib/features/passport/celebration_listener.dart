import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../common/gamification_providers.dart';

/// Opens the badge celebration when a new badge lands (for example right
/// after a host checks the customer in), once per badge, in customer mode.
class CelebrationListener extends ConsumerStatefulWidget {
  const CelebrationListener({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<CelebrationListener> createState() => _CelebrationListenerState();
}

class _CelebrationListenerState extends ConsumerState<CelebrationListener> {
  final Set<String> _opened = <String>{};

  static const Set<String> _blocked = <String>{Routes.welcome, Routes.login, Routes.otpPath, Routes.setup, Routes.maintenance, Routes.forceUpdate};

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onRoute);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    final v = ref.read(pendingCelebrationsProvider).value;
    if (v != null && v.isNotEmpty) _maybeOpen(v);
  }

  void _maybeOpen(List<CelebrationVm> pending) {
    final session = ref.read(sessionProvider).value;
    if (session == null || session.hostMode || session.needsProfileSetup || pending.isEmpty) return;
    final next = pending.firstWhere((c) => !_opened.contains(c.badge.id), orElse: () => pending.first);
    if (_opened.contains(next.badge.id)) return;
    final path = widget.router.routerDelegate.currentConfiguration.uri.path;
    if (path.startsWith('/celebration') || _blocked.contains(path)) return;
    _opened.add(next.badge.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.router.push(Routes.celebration(next.badge.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<CelebrationVm>>>(pendingCelebrationsProvider, (_, next) {
      final v = next.value;
      if (v != null) _maybeOpen(v);
    });
    return widget.child;
  }
}
