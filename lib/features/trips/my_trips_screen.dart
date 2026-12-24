import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../core/responsive.dart';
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
  DateTimeRange? _dateRange;
  final TextEditingController _search = TextEditingController();
  String _text = '';
  String? _selected;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => mounted ? setState(() {}) : null,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    _tick?.cancel();
    super.dispose();
  }

  _TripTab _tabOf(TripVm t, DateTime now) {
    final s = t.booking.status;
    if (s.isCancelledLike) return _TripTab.cancelled;
    if (s == BookingStatus.completed || t.slot.endsAt.isBefore(now))
      return _TripTab.past;
    return _TripTab.upcoming;
  }

  Future<void> _pickDateRange() async {
    final now = ref.read(clockProvider).now().ist;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _dateRange,
      helpText: 'Filter bookings by date',
    );
    if (picked != null && mounted) setState(() => _dateRange = picked);
  }

  bool _matchesDateRange(TripVm trip) {
    final range = _dateRange;
    if (range == null) return true;
    final date = trip.slot.startsAt.istDate;
    DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    return !date.isBefore(day(range.start)) && !date.isAfter(day(range.end));
  }

  bool _matchesText(TripVm trip) =>
      _text.isEmpty || trip.booking.code.toLowerCase().contains(_text) || trip.experience.title.toLowerCase().contains(_text);

  void _clearFilters() {
    _search.clear();
    setState(() {
      _text = '';
      _dateRange = null;
    });
  }


  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(myTripsProvider);
    final signedOut = ref.watch(
      sessionProvider.select((s) => s.hasValue && s.value == null),
    );
    final now = ref.read(clockProvider).now();
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'Bookings',
        showBack: false,
        actions: <Widget>[
          AppIconButton(
            icon: Icons.receipt_long_rounded,
            label: 'Payments and invoices',
            filled: true,
            onPressed: () => context.push(Routes.payments),
          ),
          AppIconButton(
            icon: Icons.tune_rounded,
            label: _dateRange == null
                ? 'Filter bookings by date'
                : 'Change date filter',
            filled: _dateRange != null,
            onPressed: _pickDateRange,
          ),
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
                tabs: const <(_TripTab, String)>[
                  (_TripTab.upcoming, 'Upcoming'),
                  (_TripTab.past, 'Past'),
                  (_TripTab.cancelled, 'Cancelled'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (trips.value?.isNotEmpty ?? false) ...<Widget>[
            Padding(
              padding: AppSpacing.pageInsets,
              child: ContentWidth(
                child: SearchField(controller: _search, hint: 'Search your bookings', onChanged: (v) => setState(() => _text = v.trim().toLowerCase())),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_dateRange != null)
            Padding(
              padding: AppSpacing.pageInsets,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _dateRange = null),
                  icon: const AppIcon(Icons.close_rounded, size: AppSizes.iconSm),
                  label: Text(
                    'Date filter: ${DateFormat('d MMM', 'en_US').format(_dateRange!.start)} – ${DateFormat('d MMM', 'en_US').format(_dateRange!.end)}',
                  ),
                ),
              ),
            ),
          Expanded(
            child: AsyncView<List<TripVm>>(
              value: trips,
              onRetry: () => ref.invalidate(myTripsProvider),
              skeleton: const SkeletonList(count: 3),
              builder: (context, all) {
                final list = all
                    .where((t) => _tabOf(t, now) == _tab && _matchesDateRange(t) && _matchesText(t))
                    .toList()
                  ..sort(
                    (a, b) => _tab == _TripTab.upcoming
                        ? a.slot.startsAt.compareTo(b.slot.startsAt)
                        : b.slot.startsAt.compareTo(a.slot.startsAt),
                  );
                if (signedOut) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.navClearance,
                    ),
                    child: EmptyState(
                      illustration: const SceneCards(WelcomeScene.taxi),
                      title: 'Your bookings live here',
                      message: 'Log in to see your bookings, tickets and past trips.',
                      actionLabel: 'Log in',
                      onAction: () =>
                          requireSignIn(context, ref, SignInReason.account),
                    ),
                  );
                }
                final empty = switch (_tab) {
                  _TripTab.upcoming => EmptyState(
                    illustration: const SceneCards(
                      WelcomeScene.taxi,
                      sticker: Sticker('Where to next?'),
                    ),
                    title: 'No upcoming bookings',
                    message: 'Find something new to do near you.',
                    actionLabel: 'Explore',
                    onAction: () => context.go(Routes.explore),
                    secondaryLabel: 'Plan my weekend',
                    onSecondary: () => context.go(Routes.plan),
                  ),
                  _TripTab.past => const EmptyState(
                    illustration: SceneCards(
                      WelcomeScene.photos,
                      sticker: Sticker('Memories', color: AppColors.coral),
                    ),
                    title: 'Your past bookings will show here',
                    message: 'After each trip you can rate it and play trivia.',
                  ),
                  _TripTab.cancelled => const EmptyState(
                    illustration: SceneCards(
                      WelcomeScene.sail,
                      sticker: Sticker(
                        'All clear',
                        color: AppColors.greenLight,
                      ),
                    ),
                    title: 'Nothing cancelled',
                    message: 'Good going!',
                  ),
                };
                if (list.isEmpty && (_text.isNotEmpty || _dateRange != null)) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches',
                    message: 'No bookings on this tab fit your search.',
                    actionLabel: 'Clear filters',
                    onAction: _clearFilters,
                  );
                }
                if (list.isEmpty) return empty;
                return LayoutBuilder(
                  builder: (context, c) {
                    final listView = ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        AppSpacing.navClearance,
                      ),
                      itemCount: list.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, i) => StaggerIn(
                        index: i,
                        child: _TripCard(
                          trip: list[i],
                          now: now,
                          selected:
                              c.maxWidth >= 840 &&
                              list[i].booking.code == _selected,
                          onTap: () {
                            if (c.maxWidth >= 840) {
                              setState(() => _selected = list[i].booking.code);
                            } else {
                              final b = list[i].booking;
                              context.push(
                                b.status == BookingStatus.awaitingFriends
                                    ? Routes.splitWaiting(b.code)
                                    : Routes.booking(b.code),
                              );
                            }
                          },
                        ),
                      ),
                    );
                    if (c.maxWidth < 840) return listView;
                    final code = list.any((t) => t.booking.code == _selected)
                        ? _selected!
                        : list.first.booking.code;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(width: 400, child: listView),
                        const VerticalDivider(
                          width: 1,
                          color: AppColors.divider,
                        ),
                        Expanded(
                          child: BookingDetailPane(
                            key: ValueKey<String>(code),
                            code: code,
                          ),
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
  const _TripCard({
    required this.trip,
    required this.now,
    required this.onTap,
    this.selected = false,
  });

  final TripVm trip;
  final DateTime now;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = AppResponsive.scale(context);
    final b = trip.booking;
    final pendingFriends = b.status == BookingStatus.awaitingFriends
        ? trip.pendingShares
        : 0;
    final hold = b.holdExpiresAt;
    final rate = b.status == BookingStatus.completed && !trip.hasReview;
    final today =
        trip.slot.startsAt.isSameIstDay(now) &&
        b.status == BookingStatus.confirmed;
    return AppCard(
      onTap: onTap,
      pop: selected || today,
      semanticLabel:
          '${trip.experience.title}, ${trip.slot.startsAt.dayTime}, ${b.status.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExperienceImage(
                url: trip.coverImage,
                categoryId: trip.experience.categoryId,
                alt: trip.experience.title,
                width: 80 * scale,
                height: 80 * scale,
                borderRadius: AppResponsive.radius(context, AppRadii.mdR),
                cacheWidth: (240 * scale).round(),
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
                        Sticker(
                          trip.slot.startsAt.dayMonth,
                          color: today ? AppColors.sun : AppColors.sky,
                          compact: true,
                        ),
                        if (trip.offer == null)
                          b.status.pill.copyWith(compact: true)
                        else
                          offerPill.copyWith(compact: true),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      trip.experience.title,
                      style: AppText.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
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
              decoration: const BoxDecoration(
                color: AppColors.sunLight,
                borderRadius: AppRadii.mdR,
              ),
              child: Row(
                children: <Widget>[
                  const AppIcon(Icons.timer_rounded, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '$pendingFriends ${pendingFriends == 1 ? 'friend hasn’t' : 'friends haven’t'} paid · ${formatCountdown(hold.difference(now))} left',
                      style: AppText.small.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (b.status == BookingStatus.pendingPayment) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Payment pending. Tap to complete or check status.',
              style: AppText.small.copyWith(color: AppColors.danger),
            ),
          ],
          if (today) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'It’s today! Show my ticket',
              onPressed: () => context.push(Routes.tripDay(b.code)),
            ),
          ],
          if (rate) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Rate it${xpNote(ref, 30)}',
              icon: Icons.star_rounded,
              variant: AppButtonVariant.sun,
              onPressed: () => context.push(Routes.writeReview(b.code)),
            ),
          ],
        ],
      ),
    );
  }
}
