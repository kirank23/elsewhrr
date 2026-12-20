import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/booking_widgets.dart';
import '../common/customer_providers.dart';

/// Step 1 of booking: date, time and guests. A full session offers the
/// waitlist instead.
class PickDateScreen extends ConsumerStatefulWidget {
  const PickDateScreen({super.key, required this.slug, this.slotId});

  final String slug;

  /// Picked already, e.g. from a waitlist offer or a friend's trip.
  final String? slotId;

  @override
  ConsumerState<PickDateScreen> createState() => _PickDateScreenState();
}

class _PickDateScreenState extends ConsumerState<PickDateScreen> {
  late String? _slotId = widget.slotId;
  int _guests = 2;
  bool _busy = false;

  Future<void> _waitlist(SlotVm s, {required bool leave}) async {
    if (!await requireSignIn(context, ref, SignInReason.book) || !mounted) return;
    setState(() => _busy = true);
    final repo = ref.read(slotRepositoryProvider);
    final r = leave ? await repo.leaveWaitlist(s.slot.id) : await repo.joinWaitlist(s.slot.id, _guests);
    if (!mounted) return;
    setState(() => _busy = false);
    final f = r.failureOrNull;
    if (f != null) return Toast.show(context, f.message, kind: ToastKind.error);
    Toast.show(
      context,
      leave
          ? 'You’ve left the waitlist'
          : 'You’re on the waitlist. If ${_guests == 1 ? 'a seat opens' : '$_guests seats open'} up, we’ll hold ${_guests == 1 ? 'it' : 'them'} for 30 minutes.',
      kind: ToastKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(experienceDetailProvider(widget.slug));
    final e = detail.value?.experience;
    return AppScaffold(
      topBar: TopBar(
        title: 'Pick a date',
        kicker: e?.title,
        subtitle: e == null ? null : '${formatDurationMinutes(e.durationMinutes)} · meets at ${e.meetingPointName}',
        fallbackRoute: Routes.experience(widget.slug),
      ),
      body: AsyncView<ExperienceDetailVm?>(
        value: detail,
        onRetry: () => ref.invalidate(experienceDetailProvider(widget.slug)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        isEmpty: (d) => d == null || d.slots.where(_bookable).isEmpty,
        empty: EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'No dates right now',
          message: 'Save it to your wishlist and we’ll tell you when new dates open.',
          actionLabel: 'Back to the experience',
          onAction: () => context.canPop() ? context.pop() : context.go(Routes.experience(widget.slug)),
        ),
        builder: (context, d) => _body(d!),
      ),
    );
  }

  static bool _bookable(SlotVm s) => s.slot.status == SlotStatus.open || s.slot.status == SlotStatus.full;

  Widget _body(ExperienceDetailVm d) {
    final e = d.experience;
    final slots = d.slots.where(_bookable).toList();
    final s = slots.where((s) => s.slot.id == _slotId).firstOrNull ?? slots.where((s) => !s.isFull).firstOrNull ?? slots.first;
    final day = s.slot.startsAt.istDate;
    final days = <DateTime, List<SlotVm>>{};
    for (final x in slots) {
      days.putIfAbsent(x.slot.startsAt.istDate, () => <SlotVm>[]).add(x);
    }
    final full = s.isFull;
    final onWaitlist = ref.watch(waitlistProvider).value?[s.slot.id];
    final limit = full ? s.slot.capacity : s.seatsLeft;
    final max = limit < CheckoutRequest.maxGuests ? limit : CheckoutRequest.maxGuests;
    final guests = _guests.clamp(1, max);
    final price = s.deal?.dealPricePaise ?? e.pricePaise;
    final minAge = e.minAge ?? 0;
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, AppSpacing.md, 0, AppSpacing.xxl),
            children: <Widget>[
              ContentWidth(
                child: Padding(
                  padding: AppSpacing.pageInsets,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(s.slot.startsAt.monthYear.toUpperCase(), style: AppText.overline),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ContentWidth(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.xs),
                  child: Row(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final x in days.entries)
                        _DayTile(
                          slots: x.value,
                          selected: x.key == day,
                          otherMonth: x.key.month != days.keys.first.month,
                          onTap: () => setState(() => _slotId = (x.value.where((s) => !s.isFull).firstOrNull ?? x.value.first).slot.id),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ContentWidth(
                child: Padding(
                  padding: AppSpacing.pageInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text('TIMES', style: AppText.overline),
                      const Text('Price per person', style: AppText.caption),
                      const SizedBox(height: AppSpacing.sm),
                      for (final x in days[day]!)
                        SessionOption(
                          title: x.slot.startsAt.time,
                          subtitle: 'Ends ${x.slot.endsAt.time} · ${formatDurationMinutes(x.slot.endsAt.difference(x.slot.startsAt).inMinutes)}',
                          selected: x.slot.id == s.slot.id,
                          onTap: () => setState(() => _slotId = x.slot.id),
                          trailing: SessionPrice(slot: x, basePaise: e.pricePaise),
                        ),
                      if (full)
                        InfoNote(
                          onWaitlist != null
                              ? 'You’re on the waitlist for ${onWaitlist.seats} ${onWaitlist.seats == 1 ? 'seat' : 'seats'}. If someone cancels, we’ll hold them for you for 30 minutes.'
                              : 'This time is full. Join the waitlist and we’ll hold your seats for 30 minutes if someone cancels.',
                          icon: Icons.hourglass_top_rounded,
                        ),
                      if (s.heldForYouUntil case final until?)
                        SunNote(
                          icon: Icons.timer_rounded,
                          child: Text(
                            'We’re holding ${s.heldForYou} ${s.heldForYou == 1 ? 'seat' : 'seats'} for you until ${until.time}.',
                            style: AppText.small,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text('Guests', style: AppText.title),
                                  Text('Up to $max${minAge > 0 ? ' · ages $minAge+' : ''}', style: AppText.caption),
                                ],
                              ),
                            ),
                            GuestStepper(value: guests, max: max, onChanged: (v) => setState(() => _guests = v)),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          CancellationPolicy.isOpen(
                                allowed: e.allowCancellation,
                                startsAt: s.slot.startsAt,
                                hours: e.cancellationHours,
                                now: ref.read(clockProvider).now(),
                              )
                              ? const Icon(Icons.check_rounded, size: AppSizes.iconMd, color: AppColors.green)
                              : const Icon(Icons.info_outline_rounded, size: AppSizes.iconMd, color: AppColors.inkSoft),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              CancellationPolicy.forSession(
                                s.slot.startsAt,
                                e.cancellationHours,
                                ref.read(clockProvider).now(),
                                canCancel: e.allowCancellation,
                                canMove: e.allowDateChange,
                              ),
                              style: AppText.caption.copyWith(color: AppColors.inkSoft),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        BookBar(
          price: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('${s.slot.startsAt.dayTime} · $guests ${guests == 1 ? 'guest' : 'guests'}', style: AppText.caption, maxLines: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(full ? 'Waitlist' : Money.format(price * guests), style: AppText.price.copyWith(fontSize: 22)),
              ),
            ],
          ),
          cta: full
              ? AppButton(
                  label: onWaitlist == null ? 'Join waitlist' : 'Leave waitlist',
                  variant: onWaitlist == null ? AppButtonVariant.primary : AppButtonVariant.secondary,
                  expand: false,
                  loading: _busy,
                  onPressed: () => _waitlist(s, leave: onWaitlist != null),
                )
              : AppButton(
                  label: 'Continue',
                  expand: false,
                  onPressed: () => openCheckout(context, ref, s.slot.id, guests: guests),
                ),
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.slots, required this.selected, required this.otherMonth, required this.onTap});

  final List<SlotVm> slots;
  final bool selected;

  /// Later months show their name instead of the seats left.
  final bool otherMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final at = slots.first.slot.startsAt;
    final left = slots.fold<int>(0, (a, s) => a + (s.isFull ? 0 : s.seatsLeft));
    final note = left == 0 ? 'FULL' : (otherMonth ? at.monthYear.split(' ').first.toUpperCase() : '$left LEFT');
    final small = AppText.caption.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700);
    return Semantics(
      button: true,
      selected: selected,
      label: '${at.dayMonth}, ${left == 0 ? 'full' : '$left seats left'}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppDurations.state,
          width: 66 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.sun : AppColors.surface,
            borderRadius: AppRadii.mdR,
            border: Border.all(color: selected ? AppColors.ink : AppColors.line, width: AppSizes.outline),
            boxShadow: selected ? AppShadows.pop : AppShadows.none,
          ),
          child: Column(
            children: <Widget>[
              Text(at.weekdayName.toUpperCase(), style: small),
              Text('${at.ist.day}', style: AppText.h2),
              Text(note, style: small, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
