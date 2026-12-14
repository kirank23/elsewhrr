import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';

/// Week strip, sessions per day, add slots (optionally weekly), block a day,
/// cancel a session with refunds.
class CalendarSlotsScreen extends ConsumerStatefulWidget {
  const CalendarSlotsScreen({super.key, required this.experienceId});

  final String experienceId;

  @override
  ConsumerState<CalendarSlotsScreen> createState() => _CalendarSlotsScreenState();
}

class _CalendarSlotsScreenState extends ConsumerState<CalendarSlotsScreen> {
  DateTime? _weekStart;
  DateTime? _day;

  DateTime _startOfWeek(DateTime istDay) => istDay.subtract(Duration(days: istDay.weekday - 1));

  Future<void> _add(DateTime day, Experience e) async {
    final added = await BottomSheetX.show<int>(
      context,
      title: 'Add a session',
      builder: (_) => _AddSlotSheet(experience: e, day: day),
    );
    if (added != null && added > 0 && mounted) Toast.show(context, added == 1 ? 'Session added' : '$added sessions added', kind: ToastKind.success);
  }

  Future<void> _block(DateTime day) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Block ${DateFormat('EEE d MMM', 'en_US').format(day)}?',
      message: 'Sessions without guests that day are removed and no one can book. Sessions with guests must be cancelled one by one.',
      confirmLabel: 'Block day',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final r = await ref.read(hostRepositoryProvider).blockDay(widget.experienceId, fromIst(day.year, day.month, day.day));
    if (!mounted) return;
    r.fold(
      (n) => Toast.show(context, n == 0 ? 'Day blocked' : 'Day blocked · $n sessions removed', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  Future<void> _cancel(SlotVm s) async {
    final reason = await BottomSheetX.show<String>(
      context,
      title: 'Cancel this session?',
      builder: (_) => _CancelSheet(guests: s.slot.seatsBooked),
    );
    if (reason == null || !mounted) return;
    final r = await ref.read(hostRepositoryProvider).cancelSession(s.slot.id, reason);
    if (!mounted) return;
    r.fold(
      (n) => Toast.show(context, n == 0 ? 'Session cancelled' : 'Session cancelled · $n guests fully refunded', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider).now();
    final today = DateTime(now.ist.year, now.ist.month, now.ist.day);
    final weekStart = _weekStart ?? _startOfWeek(today);
    final day = _day ?? today;
    final slots = ref.watch(hostCalendarProvider(widget.experienceId));
    final listing = ref.watch(hostListingsProvider).value?.where((l) => l.experience.id == widget.experienceId).firstOrNull;
    final days = <DateTime>[for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    return AppScaffold(
      topBar: TopBar(title: 'Calendar', subtitle: listing?.experience.title, fallbackRoute: Routes.hostListings),
      floatingAction: listing == null || day.isBefore(today)
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(day, listing.experience),
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.onInk,
              icon: const Icon(Icons.add_rounded),
              label: Text('Add session', style: AppText.button.copyWith(color: AppColors.onInk)),
            ),
      body: AsyncView<List<SlotVm>>(
        value: slots,
        onRetry: () => ref.invalidate(hostCalendarProvider(widget.experienceId)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, all) {
          List<SlotVm> on(DateTime d) => all.where((s) {
            final i = s.slot.startsAt.ist;
            return i.year == d.year && i.month == d.month && i.day == d.day && s.slot.status != SlotStatus.cancelled;
          }).toList()..sort((a, b) => a.slot.startsAt.compareTo(b.slot.startsAt));
          final daySlots = on(day);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge * 2),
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
                        Expanded(child: Text(DateFormat('EEEE d MMMM', 'en_US').format(day), style: AppText.h3)),
                        if (!day.isBefore(today)) AppButton.ghost(label: 'Block day', size: AppButtonSize.small, onPressed: () => _block(day)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (daySlots.isEmpty)
                      EmptyState(
                        compact: true,
                        icon: Icons.event_available_outlined,
                        title: 'No sessions',
                        message: day.isBefore(today) ? 'Nothing ran this day.' : 'Add a session to start taking bookings.',
                        actionLabel: listing == null || day.isBefore(today) ? null : 'Add session',
                        onAction: listing == null || day.isBefore(today) ? null : () => _add(day, listing.experience),
                      ),
                    for (final s in daySlots)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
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
                                    Text('${s.slot.seatsBooked} of ${s.slot.capacity} booked', style: AppText.bodyStrong),
                                    if (s.hasDeal) Text('Deal: ${s.deal!.percentOff}% off', style: AppText.caption.copyWith(color: AppColors.success)),
                                    if (s.slot.repeatRule != null) const Text('Repeats weekly', style: AppText.caption),
                                  ],
                                ),
                              ),
                              if (s.slot.startsAt.isAfter(now))
                                PopupMenuButton<String>(
                                  tooltip: 'Session options',
                                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.ink),
                                  onSelected: (v) {
                                    if (v == 'checkin') context.push(Routes.checkIn(s.slot.id));
                                    if (v == 'cancel') _cancel(s);
                                  },
                                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                                    PopupMenuItem<String>(value: 'checkin', child: Text('Guest list and check-in')),
                                    PopupMenuItem<String>(value: 'cancel', child: Text('Cancel session')),
                                  ],
                                )
                              else
                                AppIconButton(
                                  icon: Icons.people_outline_rounded,
                                  label: 'Guest list',
                                  onPressed: () => context.push(Routes.checkIn(s.slot.id)),
                                ),
                            ],
                          ),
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

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.count, required this.selected, required this.past, required this.onTap});

  final DateTime day;
  final int count;
  final bool selected;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onInk : (past ? AppColors.muted : AppColors.ink);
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
            color: selected ? AppColors.ink : AppColors.surface,
            borderRadius: AppRadii.mdR,
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: <Widget>[
              Text(DateFormat('E', 'en_US').format(day).substring(0, 2), style: AppText.caption.copyWith(color: fg)),
              Text('${day.day}', style: AppText.bodyStrong.copyWith(color: fg)),
              const SizedBox(height: 2),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(shape: BoxShape.circle, color: count > 0 ? AppColors.sun : Colors.transparent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddSlotSheet extends ConsumerStatefulWidget {
  const _AddSlotSheet({required this.experience, required this.day});

  final Experience experience;
  final DateTime day;

  @override
  ConsumerState<_AddSlotSheet> createState() => _AddSlotSheetState();
}

class _AddSlotSheetState extends ConsumerState<_AddSlotSheet> {
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 0);
  late int _capacity = widget.experience.maxGroupSize;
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
          experienceId: widget.experience.id,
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
                  onPressed: _capacity >= widget.experience.maxGroupSize ? null : () => setState(() => _capacity++),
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

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({required this.guests});

  final int guests;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  String? _reason;
  static const List<String> _reasons = <String>['Heavy rain or safety', 'I’m unwell', 'Venue unavailable', 'Too few guests', 'Something else'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.guests == 0
                  ? 'No one has booked yet.'
                  : 'All ${widget.guests} guests get a full refund plus a goodwill credit, and we let them know straight away. Frequent cancellations affect Star Host status.',
              style: AppText.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[for (final r in _reasons) AppChip(label: r, selected: _reason == r, onTap: () => setState(() => _reason = r))],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton.danger(label: 'Cancel session', onPressed: _reason == null ? null : () => Navigator.of(context).pop(_reason)),
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(label: 'Keep it', onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
