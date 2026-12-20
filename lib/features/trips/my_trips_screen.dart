import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_labels.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import 'manage_booking_screen.dart';

enum _TripTab { upcoming, past, cancelled }

class MyTripsScreen extends ConsumerStatefulWidget {
  const MyTripsScreen({super.key});

  @override
  ConsumerState<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends ConsumerState<MyTripsScreen> {
  _TripTab _tab = _TripTab.upcoming;
  String? _selected;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  _TripTab _tabOf(TripVm t, DateTime now) {
    final s = t.booking.status;
    if (s.isCancelledLike) return _TripTab.cancelled;
    if (s == BookingStatus.completed || t.slot.endsAt.isBefore(now)) return _TripTab.past;
    return _TripTab.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(myTripsProvider);
    final signedOut = ref.watch(sessionProvider.select((s) => s.hasValue && s.value == null));
    final now = ref.read(clockProvider).now();
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'My trips',
        showBack: false,
        actions: <Widget>[
          AppIconButton(icon: Icons.receipt_long_rounded, label: 'Payments and invoices', filled: true, onPressed: () => context.push(Routes.payments)),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: AppSpacing.pageInsets,
            child: ContentWidth(
              child: SegmentedTabs<_TripTab>(
                selected: _tab,
                onChanged: (v) => setState(() => _tab = v),
                tabs: const <(_TripTab, String)>[(_TripTab.upcoming, 'Upcoming'), (_TripTab.past, 'Past'), (_TripTab.cancelled, 'Cancelled')],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AsyncView<List<TripVm>>(
              value: trips,
              onRetry: () => ref.invalidate(myTripsProvider),
              skeleton: const SkeletonList(count: 3),
              builder: (context, all) {
                final list = all.where((t) => _tabOf(t, now) == _tab).toList()
                  ..sort((a, b) => _tab == _TripTab.upcoming ? a.slot.startsAt.compareTo(b.slot.startsAt) : b.slot.startsAt.compareTo(a.slot.startsAt));
                if (signedOut) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
                    child: EmptyState(
                      illustration: const SceneCards(WelcomeScene.taxi),
                      title: 'Your trips live here',
                      message: 'Log in to see your bookings, tickets and past trips.',
                      actionLabel: 'Log in',
                      onAction: () => requireSignIn(context, ref, SignInReason.account),
                    ),
                  );
                }
                final empty = switch (_tab) {
                  _TripTab.upcoming => EmptyState(
                    illustration: const SceneCards(WelcomeScene.taxi, sticker: Sticker('Where to next?')),
                    title: 'No trips planned yet',
                    message: 'Find something new to do near you.',
                    actionLabel: 'Explore',
                    onAction: () => context.go(Routes.explore),
                    secondaryLabel: 'Plan my weekend',
                    onSecondary: () => context.go(Routes.plan),
                  ),
                  _TripTab.past => const EmptyState(
                    illustration: SceneCards(WelcomeScene.photos, sticker: Sticker('Memories', color: AppColors.coral)),
                    title: 'Your adventures will show here',
                    message: 'After each trip you can rate it and play trivia.',
                  ),
                  _TripTab.cancelled => const EmptyState(
                    illustration: SceneCards(WelcomeScene.sail, sticker: Sticker('All clear', color: AppColors.greenLight)),
                    title: 'Nothing cancelled',
                    message: 'Good going!',
                  ),
                };
                if (list.isEmpty) return empty;
                return LayoutBuilder(
                  builder: (context, c) {
                    final listView = ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.navClearance),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) => StaggerIn(
                        index: i,
                        child: _TripCard(
                          trip: list[i],
                          now: now,
                          selected: c.maxWidth >= 840 && list[i].booking.code == _selected,
                          onTap: () {
                            if (c.maxWidth >= 840) {
                              setState(() => _selected = list[i].booking.code);
                            } else {
                              final b = list[i].booking;
                              context.push(b.status == BookingStatus.awaitingFriends ? Routes.splitWaiting(b.code) : Routes.booking(b.code));
                            }
                          },
                        ),
                      ),
                    );
                    if (c.maxWidth < 840) return listView;
                    final code = list.any((t) => t.booking.code == _selected) ? _selected! : list.first.booking.code;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(width: 400, child: listView),
                        const VerticalDivider(width: 1, color: AppColors.divider),
                        Expanded(
                          child: BookingDetailPane(key: ValueKey<String>(code), code: code),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip, required this.now, required this.onTap, this.selected = false});

  final TripVm trip;
  final DateTime now;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = trip.booking;
    final pendingFriends = b.status == BookingStatus.awaitingFriends ? trip.pendingShares : 0;
    final hold = b.holdExpiresAt;
    final rate = b.status == BookingStatus.completed && !trip.hasReview;
    final today = trip.slot.startsAt.isSameIstDay(now) && b.status == BookingStatus.confirmed;
    return AppCard(
      onTap: onTap,
      pop: selected || today,
      semanticLabel: '${trip.experience.title}, ${trip.slot.startsAt.dayTime}, ${b.status.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExperienceImage(
                url: trip.coverImage,
                categoryId: trip.experience.categoryId,
                alt: trip.experience.title,
                width: 66,
                height: 66,
                borderRadius: AppRadii.mdR,
                cacheWidth: 200,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Sticker(trip.slot.startsAt.dayMonth, color: today ? AppColors.sun : AppColors.sky),
                        if (trip.offer == null) b.status.pill else offerPill,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(trip.experience.title, style: AppText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(
                      '${trip.slot.startsAt.time} · ${b.guests} ${b.guests == 1 ? 'guest' : 'guests'} · ${Money.format(b.totalPaise)}',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (pendingFriends > 0 && hold != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(color: AppColors.sunLight, borderRadius: AppRadii.mdR),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.timer_rounded, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '$pendingFriends ${pendingFriends == 1 ? 'friend hasn’t' : 'friends haven’t'} paid · ${formatCountdown(hold.difference(now))} left',
                      style: AppText.small.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (b.status == BookingStatus.pendingPayment) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text('Payment pending. Tap to complete or check status.', style: AppText.small.copyWith(color: AppColors.danger)),
          ],
          if (today) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'It’s today! Open trip day', size: AppButtonSize.small, onPressed: () => context.push(Routes.tripDay(b.code))),
          ],
          if (rate) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Rate it${xpNote(ref, 30)}',
              icon: Icons.star_rounded,
              size: AppButtonSize.small,
              variant: AppButtonVariant.sun,
              onPressed: () => context.push(Routes.writeReview(b.code)),
            ),
          ],
          if (b.status == BookingStatus.completed) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton.ghost(
              label: 'Swap stubs',
              icon: Icons.confirmation_number_outlined,
              onPressed: () => context.push(Routes.stubSwap(trip.slot.id)),
            ),
          ],
        ],
      ),
    );
  }
}
