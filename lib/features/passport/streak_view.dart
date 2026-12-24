import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../domain/gamification/streak_rules.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// The monthly streak: how long it is, what to do next and by when, the months
/// as a path, and the rules in three lines.
class StreakView extends StatelessWidget {
  const StreakView({super.key, required this.months, required this.best, required this.passes, required this.timeline, required this.now});

  final int months;
  final int best;

  /// Free passes left this year.
  final int passes;
  final List<(DateTime, StreakMonth)> timeline;
  final DateTime now;

  static String _month(DateTime m) => DateFormat('MMMM', 'en_US').format(m);
  static String _months(int n) => '$n ${n == 1 ? 'month' : 'months'}';

  @override
  Widget build(BuildContext context) {
    final month = StreakRules.monthOf(now);
    final done = timeline.any((t) => t.$1 == month && t.$2 == StreakMonth.trip);
    final last = DateTime.utc(month.year, month.month + 1, 0);
    final daysLeft = last.day - now.toUtc().add(StreakRules.ist).day;
    final next = DateTime.utc(month.year, month.month + 1);
    final (title, line) = switch ((done, months)) {
      (true, _) => ('${_month(month)} is done', 'Go on a trip in ${_month(next)} to make it ${months + 1}.'),
      (false, 0) => ('Start your streak', 'Go on one trip by ${last.day} ${_month(month)} and it begins.'),
      _ => ('Keep it going', 'Go on one trip by ${last.day} ${_month(month)} to make it ${months + 1}.'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          pop: true,
          color: AppColors.coral,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              MergeSemantics(
                child: Row(
                  children: <Widget>[
                    const FlickeringFlame(size: 56),
                    const SizedBox(width: AppSpacing.md),
                    Text('$months', style: AppText.hero),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text('${months == 1 ? 'month' : 'months'} in a row', style: AppText.h2)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: AppText.title)),
                  if (!done) StatusPill(label: daysLeft == 0 ? 'Last day' : '$daysLeft ${daysLeft == 1 ? 'day' : 'days'} left', color: AppColors.sun),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(line, style: AppText.body.copyWith(color: AppColors.ink)),
              if (!done) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Find a trip', onPressed: () => context.go(Routes.explore)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (i, (m, s)) in timeline.indexed)
                Expanded(
                  child: _MonthStep(
                    month: m,
                    state: s,
                    current: m == month,
                    joinsLeft: i > 0 && _joined(timeline[i - 1].$2, s),
                    joinsRight: i < timeline.length - 1 && _joined(s, timeline[i + 1].$2),
                    first: i == 0,
                    last: i == timeline.length - 1,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _Rule(icon: Icons.confirmation_number_outlined, title: 'One trip a month', line: 'Check in on any trip and the month counts.'),
              const SizedBox(height: AppSpacing.lg),
              _Rule(
                icon: Icons.shield_rounded,
                title: passes > 0 ? '1 free pass left this year' : 'Free pass used this year',
                line: passes > 0 ? 'Miss one month and it saves your streak by itself.' : 'You get a new one in January.',
              ),
              const SizedBox(height: AppSpacing.lg),
              _Rule(
                icon: Icons.emoji_events_outlined,
                title: 'Your best: ${_months(best)}',
                line: months > 0 && months >= best ? 'You’re on it right now.' : '${_months(best - months + 1)} more to beat it.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  static bool _counts(StreakMonth s) => s == StreakMonth.trip || s == StreakMonth.saved;
  static bool _joined(StreakMonth a, StreakMonth b) => _counts(a) && _counts(b);
}

/// One stop on the path, with the line to its neighbours.
class _MonthStep extends StatelessWidget {
  const _MonthStep({
    required this.month,
    required this.state,
    required this.current,
    required this.joinsLeft,
    required this.joinsRight,
    required this.first,
    required this.last,
  });

  final DateTime month;
  final StreakMonth state;
  final bool current;
  final bool joinsLeft;
  final bool joinsRight;
  final bool first;
  final bool last;

  static const double _size = 38;

  Widget _line({required bool on, required bool hidden}) => Expanded(
    child: Container(height: 4, color: hidden ? Colors.transparent : (on ? AppColors.ink : AppColors.line)),
  );

  @override
  Widget build(BuildContext context) {
    final (fill, icon) = switch (state) {
      StreakMonth.trip => (AppColors.sun, Icons.check_rounded),
      StreakMonth.saved => (AppColors.sky, Icons.shield_rounded),
      StreakMonth.now => (AppColors.surface, Icons.local_fire_department_outlined),
      StreakMonth.missed || StreakMonth.next => (AppColors.surface, null),
    };
    final faint = state == StreakMonth.missed || state == StreakMonth.next;
    return Semantics(
      label: '${StreakView._month(month)}: ${state.spoken}',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _line(on: joinsLeft, hidden: first),
              Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(width: AppSizes.outline, color: faint ? AppColors.locked : (state == StreakMonth.now ? AppColors.coral : AppColors.ink)),
                ),
                child: icon == null ? null : AppIcon(icon, size: 18),
              ),
              _line(on: joinsRight, hidden: last),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              current ? 'Now' : DateFormat('MMM', 'en_US').format(month),
              style: AppText.caption.copyWith(
                color: faint ? null : AppColors.ink,
                fontWeight: faint ? null : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.icon, required this.title, required this.line});

  final IconData icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppIcon(icon, size: AppSizes.iconMd),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: AppText.title),
              Text(line, style: AppText.smallMuted),
            ],
          ),
        ),
      ],
    ),
  );
}
