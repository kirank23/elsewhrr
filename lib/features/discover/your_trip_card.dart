import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../domain/trip_group_rules.dart';
import '../../domain/trip_reminder.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/trip.dart';

/// The trip to get ready for: the first one that is tomorrow, today or on now.
final yourTripProvider = Provider.autoDispose<TripVm?>((ref) {
  final me = ref.watch(sessionProvider).value?.userId;
  final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
  for (final t in ref.watch(myTripsProvider).value ?? const <TripVm>[]) {
    final going = t.booking.status == BookingStatus.confirmed || t.booking.status == BookingStatus.completed;
    final mine = t.guests.any((g) => g.userId == me && g.status != GuestStatus.cancelled && g.status != GuestStatus.noShow);
    if (going && mine && t.offer == null && TripReminder.onHome(startsAt: t.slot.startsAt, endsAt: t.slot.endsAt, now: now)) return t;
  }
  return null;
});

/// Time, place, what to bring, the host and the group chat, on Home from the
/// day before. Takes no room otherwise.
class YourTripCard extends ConsumerWidget {
  const YourTripCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(yourTripProvider);
    if (vm == null) return const SizedBox.shrink();
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    final e = vm.experience;
    final start = vm.slot.startsAt;
    final started = !now.isBefore(start);
    final today = start.isSameIstDay(now);
    final left = start.difference(now);
    final when = started
        ? 'Happening now'
        : left < const Duration(hours: 3)
        ? 'Starts in ${formatCountdown(left)}'
        : today
        ? 'Today'
        : 'Tomorrow';
    final groupOpens = TripGroupRules.opensAt(start);
    final groupOpen = !now.isBefore(groupOpens);
    final known = meetingPointKnown(e, start, now);
    void open() => context.push(Routes.tripDay(vm.booking.code));
    return Padding(
      padding: AppSpacing.pageInsets.copyWith(top: AppSpacing.lg),
      child: AppCard(
        pop: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                Semantics(header: true, child: const Text('Your trip', style: AppText.overline)),
                Sticker(when, color: started ? AppColors.greenLight : AppColors.sky, icon: Icons.timer_rounded),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(e.title, style: AppText.h3),
            const SizedBox(height: AppSpacing.sm),
            _Line(icon: Icons.schedule_rounded, text: start.dayTime, strong: true),
            _Line(
              icon: Icons.place_outlined,
              text: meetingPointText(e, start, now),
              link: known ? 'Directions' : null,
              onLink: () => openDirections(context, e),
            ),
            if (e.whatToBring.isNotEmpty) _Line(icon: Icons.backpack_outlined, text: 'Bring: ${e.whatToBring.map(_lower).join(', ')}'),
            _Line(icon: Icons.person_pin_circle_outlined, text: hostStatusLine(vm, now), strong: vm.slot.hostStatus != null, live: true),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Ticket and trip details', size: AppButtonSize.small, onPressed: open),
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(
              label: groupOpen ? 'Group chat' : 'Chat opens ${groupOpens.isSameIstDay(now) ? _hour(groupOpens) : groupOpens.deadline(now)}',
              size: AppButtonSize.small,
              onPressed: groupOpen ? () => openTripGroup(context, ref, vm.booking.id) : null,
            ),
          ],
        ),
      ),
    );
  }

  static String _hour(DateTime t) => t.time.replaceFirst(':00', '');

  static String _lower(String s) => s.length > 1 && s[1] == s[1].toLowerCase() ? s[0].toLowerCase() + s.substring(1) : s;
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.strong = false, this.live = false, this.link, this.onLink});

  final IconData icon;
  final String text;
  final bool strong;

  /// Read out when it changes.
  final bool live;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: AppIcon(icon, size: AppSizes.iconSm, color: AppColors.ink),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  liveRegion: live,
                  child: Text(text, style: strong ? AppText.small.copyWith(fontWeight: FontWeight.w700) : AppText.small),
                ),
                if (link != null)
                  Semantics(
                    button: true,
                    child: InkWell(
                      onTap: onLink,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text(link!, style: AppText.link),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
