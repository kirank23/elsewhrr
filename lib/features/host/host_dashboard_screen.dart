import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/host_providers.dart';
import '../discover/experience_details_screen.dart' show ReviewTile;
import 'host_status_picker.dart';

/// Host "Today": earned this month, shortcuts, the next session, empty seats
/// and the latest review.
class HostDashboardScreen extends ConsumerWidget {
  const HostDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(hostDashboardProvider);
    final ready = dash.value != null;
    return AppScaffold(
      hasFloatingNav: true,
      // The ink header runs behind the status bar and clears it itself.
      safeTop: !ready,
      body: AsyncView<HostDashboardVm?>(
        value: dash,
        onRetry: () => ref.invalidate(hostDashboardProvider),
        skeleton: const SkeletonList(count: 5),
        isEmpty: (v) => v == null,
        empty: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'You’re not a host yet',
          message: 'Apply to host and share your neighbourhood with travellers.',
          actionLabel: 'Become a host',
          onAction: () => context.push(Routes.hostApply),
        ),
        builder: (context, v) => _Body(vm: v!),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.vm});

  final HostDashboardVm vm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(hostSessionsProvider).value ?? const <SessionVm>[];
    final h = vm.host;
    final next = vm.nextSession;
    final empty = vm.emptySeatSlots.fold<int>(0, (a, s) => a + s.seatsLeft);
    final needs = vm.nextSessionGuests.where((g) => g.note != null && g.note!.isNotEmpty).take(4).toList();
    final solo = <String, int>{};
    for (final g in vm.nextSessionGuests) {
      solo[g.bookingId] = (solo[g.bookingId] ?? 0) + 1;
    }
    final soloCount = solo.values.where((n) => n == 1).length;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
      children: <Widget>[
        _Header(vm: vm),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, 0),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (vm.pendingApplication || OnboardingSteps.done(h.onboardingSteps) < OnboardingSteps.all.length)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AppCard(
                      color: AppColors.sunLight,
                      shadow: false,
                      onTap: () => context.push(Routes.hostNextSteps),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.checklist_rounded),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'Finish setting up: ${OnboardingSteps.done(h.onboardingSteps)} of ${OnboardingSteps.all.length} steps done',
                              style: AppText.bodyStrong,
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ShortcutGrid(
                  items: <Shortcut>[
                    Shortcut(label: 'Add slots', icon: Icons.add_rounded, color: AppColors.sun, onTap: () => context.go(Routes.hostCalendar)),
                    Shortcut(label: 'Listings', icon: Icons.view_agenda_rounded, onTap: () => context.push(Routes.hostListings)),
                    Shortcut(
                      label: 'Messages',
                      icon: Icons.chat_bubble_outline_rounded,
                      color: AppColors.greenLight,
                      onTap: () => context.go(Routes.hostMessages),
                    ),
                    Shortcut(label: 'Payouts', icon: Icons.payments_outlined, color: AppColors.violetLight, onTap: () => context.go(Routes.hostEarnings)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                if (next == null)
                  const EmptyState(
                    compact: true,
                    icon: Icons.event_available_outlined,
                    title: 'No sessions coming up',
                    message: 'Add slots from Calendar to start taking bookings.',
                  )
                else
                  AppCard(
                    pop: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            const Sticker('Next up', color: AppColors.sky),

                            Text(
                              '${next.seatsBooked} / ${next.capacity}',
                              style: AppText.h3,
                              semanticsLabel: '${next.seatsBooked} of ${next.capacity} seats booked',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(vm.nextSessionExperience?.title ?? 'Session', style: AppText.h3),
                        Text(next.startsAt.dayTime, style: AppText.smallMuted),
                        const SizedBox(height: AppSpacing.md),
                        ExcludeSemantics(child: ProgressBar(value: next.capacity == 0 ? 0 : next.seatsBooked / next.capacity)),
                        if (soloCount > 0) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Sticker('$soloCount solo', color: AppColors.violetLight),
                          ),
                        ],
                        if (needs.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          for (final g in needs)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Icon(Icons.push_pin_rounded, size: AppSizes.iconSm, color: AppColors.coral),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(child: Text('${g.name.split(' ').first}: ${g.note}', style: AppText.small)),
                                ],
                              ),
                            ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        HostStatusPicker(slot: next),
                        AppButton(label: 'Check guests in', icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push(Routes.checkIn(next.id))),
                      ],
                    ),
                  ),
                if (sessions.length > 1) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  SettingsGroup(
                    title: 'Today',
                    children: <Widget>[
                      for (final s in sessions)
                        SettingsRow(
                          title: s.experience.title,
                          subtitle: '${s.slot.startsAt.time} · ${s.checkedIn}/${s.guests.length} checked in',
                          icon: Icons.event_rounded,
                          onTap: () => context.push(Routes.checkIn(s.slot.id)),
                        ),
                    ],
                  ),
                ],
                if (vm.emptySeatSlots.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    color: AppColors.coral,
                    pop: true,
                    onTap: () => context.push(Routes.fillSeats),
                    semanticLabel: '$empty empty seats in the next 72 hours. Fill them with a deal',
                    child: Row(
                      children: <Widget>[
                        Text('$empty', style: AppText.display.copyWith(color: AppColors.onInk)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('empty ${empty == 1 ? 'seat' : 'seats'} in the next 3 days', style: AppText.title.copyWith(color: AppColors.onInk)),
                              Text('Fill them with a last-minute deal', style: AppText.small.copyWith(color: AppColors.onInk)),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        const Icon(Icons.arrow_forward_rounded, color: AppColors.onInk),
                      ],
                    ),
                  ),
                ],
                if (vm.latestReview != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  ReviewTile(
                    vm: vm.latestReview!,
                    actions: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: AppButton.secondary(
                        label: vm.latestReview!.review.hostReply == null ? 'Say thanks' : 'See all reviews',
                        size: AppButtonSize.small,
                        expand: false,
                        onPressed: () => context.push(Routes.hostReviews),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Greeting and this month's money on ink, behind the status bar.
class _Header extends ConsumerWidget {
  const _Header({required this.vm});

  final HostDashboardVm vm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = vm.host;
    final now = ref.watch(clockProvider).now().ist;
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final greeting = now.hour < 12
        ? 'Good morning,'
        : now.hour < 17
        ? 'Good afternoon,'
        : 'Good evening,';
    final payoutsReady = h.payoutStatus == HostPayoutStatus.active;
    final rating = h.ratingCount == 0
        ? null
        : AppButton(
            label: h.ratingAvg.toStringAsFixed(1),
            semanticLabel: '${h.ratingAvg.toStringAsFixed(1)} stars. ${h.isStarHost ? 'Star Host' : 'See how to become a Star Host'}',
            icon: Icons.star_rounded,
            variant: AppButtonVariant.sun,
            size: AppButtonSize.small,
            expand: false,
            onPressed: () => context.push(Routes.starHost),
          );
    // Beside the name when it fits, otherwise under the amount.
    final roomy = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 330;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: AppColors.ink,
        padding: EdgeInsets.fromLTRB(AppSpacing.page, MediaQuery.paddingOf(context).top + AppSpacing.md, AppSpacing.page, AppSpacing.lg),
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Semantics(
                    button: true,
                    label: 'Profile and hosting mode',
                    excludeSemantics: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.push(Routes.hostProfile),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: AppSizes.tapTarget, minHeight: AppSizes.tapTarget),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Avatar(name: h.displayName, url: ref.watch(meProvider).value?.profile.avatarUrl, ring: h.isStarHost),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(greeting, style: AppText.small.copyWith(color: AppColors.mutedOnInk)),
                          Text(
                            h.shortName,
                            style: AppText.h2.copyWith(color: AppColors.onInk),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (roomy) ?rating,
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: Icons.notifications_none_rounded,
                    label: unread > 0 ? '$unread unread notifications' : 'Notifications',
                    filled: true,
                    onPressed: () => context.push(Routes.notifications),
                    child: RingingBell(unread: unread, icon: unread > 0 ? Icons.notifications_active_outlined : Icons.notifications_none_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('You earned in ${DateFormat('MMMM', 'en_US').format(now)}'.toUpperCase(), style: AppText.overline.copyWith(color: AppColors.sky)),
              Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(Money.format(vm.earningsThisMonthPaise), style: AppText.display.copyWith(color: AppColors.onInk)),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  Text('after fees and GST', style: AppText.small.copyWith(color: AppColors.mutedOnInk)),
                  if (!roomy) ?rating,
                  if (!payoutsReady)
                    AppButton(
                      label: 'Set up payouts',
                      variant: AppButtonVariant.sun,
                      size: AppButtonSize.small,
                      expand: false,
                      onPressed: () => context.push(Routes.hostPayout),
                    )
                  else if (vm.nextPayoutAt != null)
                    Sticker('Payout ${DateFormat('EEE', 'en_US').format(vm.nextPayoutAt!.ist)} · ${Money.format(vm.nextPayoutPaise)}')
                  else
                    const Sticker('No payout yet'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
