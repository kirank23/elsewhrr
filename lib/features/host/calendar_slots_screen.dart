import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/responsive.dart';
import '../../core/result.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Week strip, sessions per day (one listing, or all of them on the Calendar
/// tab when [experienceId] is null), add slots (optionally weekly), block a day,
/// and a link to cancel a session.
class CalendarSlotsScreen extends ConsumerStatefulWidget {
  const CalendarSlotsScreen({super.key, this.experienceId});

  final String? experienceId;

  @override
  ConsumerState<CalendarSlotsScreen> createState() => _CalendarSlotsScreenState();
}

class _CalendarSlotsScreenState extends ConsumerState<CalendarSlotsScreen> {
  DateTime? _weekStart;
  DateTime? _day;

  DateTime _startOfWeek(DateTime istDay) => istDay.subtract(Duration(days: istDay.weekday - 1));

  Future<void> _add(DateTime day, List<Experience> options) async {
    final added = await BottomSheetX.show<int>(
      context,
      title: 'Add a session',
      builder: (_) => _AddSlotSheet(options: options, day: day),
    );
    if (added != null && added > 0 && mounted) Toast.show(context, added == 1 ? 'Session added' : '$added sessions added', kind: ToastKind.success);
  }

  Future<void> _block(DateTime day, List<Experience> options) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Block ${DateFormat('EEE d MMM', 'en_US').format(day)}?',
      message: 'Sessions without guests that day are removed and no one can book. Sessions with guests must be cancelled one by one.',
      confirmLabel: 'Block day',
      destructive: true,
    );
    if (!ok || !mounted) return;
    var removed = 0;
    AppFailure? failure;
    for (final e in options) {
      final r = await ref.read(hostRepositoryProvider).blockDay(e.id, fromIst(day.year, day.month, day.day));
      if (!mounted) return;
      removed += r.valueOrNull ?? 0;
      failure ??= r.failureOrNull;
    }
    if (failure != null) {
      Toast.show(context, failure.message, kind: ToastKind.error);
    } else {
      Toast.show(context, removed == 0 ? 'Day blocked' : 'Day blocked · $removed sessions removed', kind: ToastKind.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider).now();
    final today = DateTime(now.ist.year, now.ist.month, now.ist.day);
    final weekStart = _weekStart ?? _startOfWeek(today);
    final day = _day ?? today;
    final id = widget.experienceId;
    final slots = id == null ? ref.watch(hostAllSlotsProvider) : ref.watch(hostCalendarProvider(id));
    final listings = ref.watch(hostListingsProvider).value ?? const <ListingVm>[];
    final listing = listings.where((l) => l.experience.id == id).firstOrNull;
    final titles = <String, String>{for (final l in listings) l.experience.id: l.experience.title};
    final options = <Experience>[
      for (final l in listings)
        if (id == null ? (l.experience.status == ExperienceStatus.live || l.experience.status == ExperienceStatus.paused) : l.experience.id == id) l.experience,
    ];
    final canEdit = options.isNotEmpty && !day.isBefore(today);
    final days = <DateTime>[for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    return AppScaffold(
      hasFloatingNav: id == null,
      topBar: TopBar(
        title: id == null ? 'Your calendar' : 'Calendar',
        subtitle: listing?.experience.title,
        showBack: id != null,
        fallbackRoute: Routes.hostListings,
        actions: <Widget>[
          if (id == null) AppIconButton(icon: Icons.storefront_rounded, label: 'Listings', filled: true, onPressed: () => context.push(Routes.hostListings)),
        ],
      ),
      body: AsyncView<List<SlotVm>>(
        value: slots,
        onRetry: () => ref.invalidate(hostCalendarProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, all) {
          List<SlotVm> on(DateTime d) => all.where((s) {
            final i = s.slot.startsAt.ist;
            return i.year == d.year && i.month == d.month && i.day == d.day && s.slot.status != SlotStatus.cancelled;
          }).toList()..sort((a, b) => a.slot.startsAt.compareTo(b.slot.startsAt));
          final daySlots = on(day);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        AppIconButton(
                          icon: Icons.chevron_left_rounded,
                          label: 'Previous week',
                          onPressed: weekStart.isAfter(_startOfWeek(today))
                              ? () => setState(() => _weekStart = weekStart.subtract(const Duration(days: 7)))
                              : null,
                        ),
                        Expanded(
                          child: Text(
                            '${DateFormat('d MMM', 'en_US').format(weekStart)} – ${DateFormat('d MMM', 'en_US').format(days.last)}',
                            style: AppText.title,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        AppIconButton(
                          icon: Icons.chevron_right_rounded,
                          label: 'Next week',
                          onPressed: () => setState(() => _weekStart = weekStart.add(const Duration(days: 7))),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        for (final d in days)
                          Expanded(
                            child: _DayCell(day: d, count: on(d).length, selected: d == day, past: d.isBefore(today), onTap: () => setState(() => _day = d)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppResponsive.tight(child: Text(DateFormat('EEEE d MMMM', 'en_US').format(day), style: AppText.h3)),
                        ),
                        if (canEdit) AppButton.ghost(label: 'Block day', onPressed: () => _block(day, options)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (daySlots.isEmpty)
                      EmptyState(
                        compact: true,
                        icon: Icons.event_available_outlined,
                        title: 'No sessions',
                        message: day.isBefore(today) ? 'Nothing ran this day.' : 'Add a session to start taking bookings.',
                      ),
                    for (final s in daySlots)
                      _Session(
                        onCancel: s.slot.startsAt.isAfter(now) ? () => context.push(Routes.cancelSession(s.slot.id)) : null,
                        child: AppCard(
                          pop: s.slot.startsAt.isAfter(now),
                          child: AppResponsive.tight(
                            child: Row(
                              children: <Widget>[
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(s.slot.startsAt.time, style: AppText.title),
                                    Text('to ${s.slot.endsAt.time}', style: AppText.caption),
                                  ],
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      if (id == null && titles[s.slot.experienceId] != null) Text(titles[s.slot.experienceId]!, style: AppText.bodyStrong),
                                      Text('${s.slot.seatsBooked} of ${s.slot.capacity} booked', style: id == null ? AppText.small : AppText.bodyStrong),
                                      if (s.hasDeal) Text('Deal: ${s.deal!.percentOff}% off', style: AppText.caption.copyWith(color: AppColors.green)),
                                      if (s.slot.repeatRule != null) const Text('Repeats weekly', style: AppText.caption),
                                    ],
                                  ),
                                ),
                                AppIconButton(
                                  icon: Icons.people_outline_rounded,
                                  label: 'Guest list and check-in',
                                  onPressed: () => context.push(Routes.checkIn(s.slot.id)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (canEdit) ...<Widget>[const SizedBox(height: AppSpacing.sm), DashedAddButton(label: 'Add a slot', onTap: () => _add(day, options))],
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      color: AppColors.sunLight,
                      pop: true,
                      onTap: () => context.push(Routes.fillSeats),
                      semanticLabel: 'Fill empty seats with a last-minute deal',
                      child: const Row(
                        children: <Widget>[
                          Expanded(child: Text('Empty seats soon? Run a last-minute deal.', style: AppText.title)),
                          AppIcon(Icons.arrow_forward_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A session card with its cancel link underneath, as in the design.
class _Session extends StatelessWidget {
  const _Session({required this.child, required this.onCancel});

  final Widget child;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        child,
        if (onCancel != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger, minimumSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget)),
            onPressed: onCancel,
            child: Text(
              'Cancel this session',
              style: AppText.small.copyWith(color: AppColors.danger, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    ),
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.count, required this.selected, required this.past, required this.onTap});

  final DateTime day;
  final int count;
  final bool selected;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = past && !selected ? AppColors.muted : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '${DateFormat('EEEE d MMMM', 'en_US').format(day)}, $count sessions',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdR,
        child: AnimatedContainer(
          duration: AppDurations.tap,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.sun : AppColors.surface,
            borderRadius: AppRadii.mdR,
            border: Border.all(color: selected ? AppColors.ink : AppColors.line, width: AppSizes.outline),
            boxShadow: selected ? AppShadows.pop : AppShadows.none,
          ),
          child: AppResponsive.tight(
            child: Column(
              children: <Widget>[
                Text(DateFormat('E', 'en_US').format(day).substring(0, 2), style: AppText.caption.copyWith(color: fg)),
                Text('${day.day}', style: AppText.bodyStrong.copyWith(color: fg)),
                const SizedBox(height: 2),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: count > 0 ? AppColors.coral : Colors.transparent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddSlotSheet extends ConsumerStatefulWidget {
  const _AddSlotSheet({required this.options, required this.day});

  final List<Experience> options;
  final DateTime day;

  @override
  ConsumerState<_AddSlotSheet> createState() => _AddSlotSheetState();
}

class _AddSlotSheetState extends ConsumerState<_AddSlotSheet> {
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 0);
  late Experience _experience = widget.options.first;
  late int _capacity = _experience.maxGroupSize;
  bool _weekly = false;
  int _weeks = 4;
  bool _busy = false;

  static const List<TimeOfDay> _presets = <TimeOfDay>[
    TimeOfDay(hour: 6, minute: 0),
    TimeOfDay(hour: 7, minute: 0),
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 16, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
  ];

  String _fmt(TimeOfDay t) => DateFormat('h:mm a', 'en_US').format(DateTime(2000, 1, 1, t.hour, t.minute)).toLowerCase();

  Future<void> _save() async {
    setState(() => _busy = true);
    final d = widget.day;
    final r = await ref
        .read(hostRepositoryProvider)
        .addSlots(
          experienceId: _experience.id,
          startsAt: fromIst(d.year, d.month, d.day, _time.hour, _time.minute),
          capacity: _capacity,
          repeatWeekly: _weekly,
          weeks: _weekly ? _weeks : 1,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((n) => Navigator.of(context).pop(n), (f) => Toast.show(context, f.message, kind: ToastKind.error));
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
            Text(DateFormat('EEEE d MMMM', 'en_US').format(widget.day), style: AppText.bodyMuted),
            const SizedBox(height: AppSpacing.md),
            if (widget.options.length > 1) ...<Widget>[
              Text('Listing', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final e in widget.options)
                    AppChip(
                      label: e.title,
                      selected: e.id == _experience.id,
                      onTap: () => setState(() {
                        _experience = e;
                        _capacity = e.maxGroupSize;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text('Start time', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final t in _presets) AppChip(label: _fmt(t), selected: t == _time, onTap: () => setState(() => _time = t)),
                AppChip(
                  label: _presets.contains(_time) ? 'Other…' : _fmt(_time),
                  icon: Icons.schedule_rounded,
                  selected: !_presets.contains(_time),
                  onTap: () async {
                    final t = await showTimePicker(context: context, initialTime: _time);
                    if (t != null) setState(() => _time = t);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                const Expanded(child: Text('Seats', style: AppText.body)),
                AppIconButton(icon: Icons.remove_rounded, label: 'Fewer seats', onPressed: _capacity <= 1 ? null : () => setState(() => _capacity--)),
                SizedBox(
                  width: 48,
                  child: Text('$_capacity', style: AppText.title, textAlign: TextAlign.center),
                ),
                AppIconButton(
                  icon: Icons.add_rounded,
                  label: 'More seats',
                  onPressed: _capacity >= _experience.maxGroupSize ? null : () => setState(() => _capacity++),
                ),
              ],
            ),
            ToggleRow(
              title: 'Repeat weekly',
              subtitle: _weekly ? 'Same time for $_weeks weeks' : null,
              value: _weekly,
              onChanged: (v) => setState(() => _weekly = v),
            ),
            if (_weekly)
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  for (final w in <int>[4, 8, 12]) AppChip(label: '$w weeks', selected: _weeks == w, onTap: () => setState(() => _weeks = w)),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: _weekly ? 'Add $_weeks sessions' : 'Add session', loading: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}
