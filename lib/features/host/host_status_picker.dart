import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/trip_reminder.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/trip.dart';

/// One tap tells every guest where the host is. Shows from 3 hours before the
/// start; before that, [explain] says when it opens.
class HostStatusPicker extends ConsumerWidget {
  const HostStatusPicker({super.key, required this.slot, this.explain = false});

  final Slot slot;
  final bool explain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    if (!TripReminder.hostCanUpdate(startsAt: slot.startsAt, endsAt: slot.endsAt, now: now)) {
      if (!explain || !now.isBefore(slot.startsAt)) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: InfoNote('From ${slot.startsAt.subtract(TripReminder.hostUpdatesFrom).shortTime(now)} you can tell guests you’re on your way.'),
      );
    }
    final at = slot.hostStatusAt;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(header: true, child: const Text('Tell guests where you are', style: AppText.title)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: <Widget>[
              for (final s in HostLiveStatus.values) AppChip(label: s.hostLabel, selected: slot.hostStatus == s, onTap: () => _set(context, ref, s)),
            ],
          ),
          if (at != null) Text('Shown to guests since ${at.time}', style: AppText.caption),
        ],
      ),
    );
  }

  Future<void> _set(BuildContext context, WidgetRef ref, HostLiveStatus s) async {
    if (slot.hostStatus == s) return;
    final r = await ref.read(hostRepositoryProvider).setLiveStatus(slot.id, s);
    if (!context.mounted) return;
    r.fold((_) => Toast.show(context, 'Guests can see this now', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }
}
