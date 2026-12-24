import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/result.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'domain/area_progress.dart';
import 'passport_providers.dart';
import 'ui/prize_badge.dart';
import 'ui/tier_up.dart';

/// Opens the gold screen when an area turns gold, also when a host's check-in
/// did it, once per area and only in customer mode. Says the rest in a toast.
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

  void _onRoute() => _maybeOpen(ref.read(stampsProvider).value);

  void _maybeOpen(List<AreaStamp>? stamps) {
    final session = ref.read(sessionProvider).value;
    if (stamps == null || session == null || session.hostMode || session.needsProfileSetup) return;
    final path = widget.router.routerDelegate.currentConfiguration.uri.path;
    if (path.startsWith('/passport/gold') || _blocked.contains(path)) return;
    for (final s in stamps) {
      if (s.seen || !_opened.add('${session.userId}|${s.areaId}')) continue;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.router.push(Routes.goldStamp(s.areaId));
      });
      return;
    }
  }

  Future<void> _say(CheckInNote note) async {
    void toast(String text, ToastKind kind) {
      final context = widget.router.routerDelegate.navigatorKey.currentContext;
      if (context != null && context.mounted) Toast.show(context, text, kind: kind);
    }

    if (note.error case final e?) return toast(e, ToastKind.error);
    final r = note.result!;
    if (!r.ok) return toast('“${note.quest.title}” couldn’t be checked in. Try again at the spot.', ToastKind.error);
    var message = 'Quest done';
    try {
      // Read here, because the page that checked in may not have loaded it.
      final area = await ref.read(passportRepositoryProvider).area(note.quest.areaId);
      final text = checkInMessage(note.quest, r, area.name, area.progress.rules);
      if (text == null) return;
      message = text;
      final context = widget.router.routerDelegate.navigatorKey.currentContext;
      if (r.tierUp && r.tier != null && context != null && context.mounted) {
        unawaited(HapticFeedback.mediumImpact());
        return await TierUpSheet.show(context, r.tier!, text);
      }
    } on AppFailure {
      // It still counted; only the numbers are missing.
    }
    if (!mounted) return;
    unawaited(HapticFeedback.lightImpact());
    toast(message, ToastKind.success);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(stampsProvider, (_, next) => _maybeOpen(next.value))
      ..listen(checkInNewsProvider, (_, next) {
        if (next != null) unawaited(_say(next));
      });
    return widget.child;
  }
}
