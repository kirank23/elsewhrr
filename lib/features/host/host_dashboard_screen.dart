import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';
import '../discover/experience_details_screen.dart' show ReviewTile;

/// Host "Today": earnings after commission, payouts, next session, nudges.
class HostDashboardScreen extends ConsumerWidget {
  const HostDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(hostDashboardProvider);
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'Today',
        showBack: false,
        actions: <Widget>[
          AppIconButton(icon: Icons.chat_bubble_outline_rounded, label: 'Messages', onPressed: () => context.push(Routes.hostMessages)),
          AppIconButton(
            icon: unread > 0 ? Icons.notifications_active_outlined : Icons.notifications_none_rounded,
            label: unread > 0 ? '$unread unread notifications' : 'Notifications',
            onPressed: () => context.push(Routes.notifications),
          ),
        ],
      ),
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

  Future<void> _reply(BuildContext context, WidgetRef ref, ReviewVm r) async {
    final text = await BottomSheetX.show<String>(context, title: 'Reply to ${r.authorName.split(' ').first}', builder: (_) => const _ReplySheet());
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    final res = await ref.read(reviewRepositoryProvider).reply(r.review.id, text.trim());
    if (!context.mounted) return;
    res.fold((_) => Toast.show(context, 'Reply posted', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(hostSessionsProvider).value ?? const <SessionVm>[];
    final h = vm.host;
    final next = vm.nextSession;
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.compact;
    final stats = <Widget>[
      StatTile(
        label: 'Earned this month',
        value: Money.compact(vm.earningsThisMonthPaise),
        caption: 'after ${Money.format(vm.commissionThisMonthPaise)} commission',
        icon: Icons.account_balance_wallet_rounded,
        onTap: () => context.go(Routes.hostEarnings),
      ),
      StatTile(
        label: 'Next payout',
        value: Money.format(vm.nextPayoutPaise),
        caption: vm.nextPayoutAt == null ? 'Nothing scheduled' : vm.nextPayoutAt!.dayTime,
        icon: Icons.schedule_rounded,
        onTap: () => context.go(Routes.hostEarnings),
      ),
      StatTile(
        label: 'Your rate',
        value: Money.formatBps(vm.currentRateBps),
        caption: h.isStarHost ? 'Star Host rate' : 'Tap for fees',
        icon: Icons.percent_rounded,
        onTap: () => context.push(Routes.hostCommission),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Hi ${h.displayName.split(' ').first}', style: AppText.h1),
              Text(
                <String>[
                  if (h.isStarHost) '★ Star Host',
                  '${h.ratingAvg.toStringAsFixed(1)} rating',
                  '${Money.groupIndian(h.guestsHosted)} guests hosted',
                ].join(' · '),
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.lg),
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
              if (wide)
                Row(
                  children: <Widget>[
                    for (final (i, s) in stats.indexed) ...<Widget>[if (i > 0) const SizedBox(width: AppSpacing.sm), Expanded(child: s)],
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    stats[0],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(child: stats[1]),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: stats[2]),
                      ],
                    ),
                  ],
                ),
              if (vm.onHoldPaise > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text('${Money.format(vm.onHoldPaise)} on hold until 24 hours after each session.', style: AppText.caption),
              ],
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Quick actions',
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  AppChip(
                    label: 'Check in guests',
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: next == null ? null : () => context.push(Routes.checkIn(next.id)),
                  ),
                  AppChip(label: 'New listing', icon: Icons.add_rounded, onTap: () => context.push(Routes.newListing)),
                  AppChip(label: 'Fill empty seats', icon: Icons.local_offer_outlined, onTap: () => context.push(Routes.fillSeats)),
                  AppChip(label: 'Star Host', icon: Icons.star_outline_rounded, onTap: () => context.push(Routes.starHost)),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Next session',
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                actionLabel: 'Calendar',
                onAction: () => context.go(Routes.hostListings),
              ),
              if (next == null)
                const EmptyState(
                  compact: true,
                  icon: Icons.event_available_outlined,
                  title: 'No sessions coming up',
                  message: 'Add slots from Listings to start taking bookings.',
                )
              else
                AppCard(
                  onTap: () => context.push(Routes.checkIn(next.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(vm.nextSessionExperience?.title ?? 'Session', style: AppText.title),
                      Text('${next.startsAt.dayTime} · ${next.seatsBooked} of ${next.capacity} booked', style: AppText.caption),
                      const SizedBox(height: AppSpacing.md),
                      if (vm.nextSessionGuests.isEmpty)
                        const Text('No guests yet.', style: AppText.smallMuted)
                      else
                        for (final g in vm.nextSessionGuests.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Avatar(name: g.name, size: AppSizes.avatarSm),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: <InlineSpan>[
                                        TextSpan(
                                          text: g.name,
                                          style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        if (g.note != null && g.note!.isNotEmpty) TextSpan(text: ' · ${g.note}', style: AppText.small),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      if (vm.nextSessionGuests.length > 6) Text('+${vm.nextSessionGuests.length - 6} more', style: AppText.caption),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(label: 'Open check-in', icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push(Routes.checkIn(next.id))),
                    ],
                  ),
                ),
              if (sessions.length > 1) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                RowGroup(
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
                  color: AppColors.skyLight,
                  shadow: false,
                  onTap: () => context.push(Routes.fillSeats),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.event_seat_outlined),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          '${vm.emptySeatSlots.length} ${vm.emptySeatSlots.length == 1 ? 'session has' : 'sessions have'} empty seats in the next 72 hours. A last-minute deal can fill them.',
                          style: AppText.small,
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
              if (vm.latestReview != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Latest review',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                ReviewTile(
                  vm: vm.latestReview!,
                  actions: vm.latestReview!.review.hostReply != null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: AppButton.secondary(
                            label: 'Reply',
                            size: AppButtonSize.small,
                            expand: false,
                            onPressed: () => _reply(context, ref, vm.latestReview!),
                          ),
                        ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ReplySheet extends StatefulWidget {
  const _ReplySheet();

  @override
  State<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<_ReplySheet> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Replies are public. Thank them and keep it friendly.', style: AppText.smallMuted),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Your reply', controller: _c, maxLines: 5, minLines: 3, maxLength: 600, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Post reply', onPressed: () => Navigator.of(context).pop(_c.text)),
          ],
        ),
      ),
    );
  }
}
