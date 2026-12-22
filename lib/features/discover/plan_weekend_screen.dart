import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'explore_state.dart';

/// Who / When / Budget / Vibe + free text → every relevant plan built only
/// from real open sessions.
class PlanWeekendScreen extends ConsumerStatefulWidget {
  const PlanWeekendScreen({super.key});

  @override
  ConsumerState<PlanWeekendScreen> createState() => _PlanWeekendScreenState();
}

class _PlanWeekendScreenState extends ConsumerState<PlanWeekendScreen> {
  PlanWho _who = PlanWho.solo;
  PlanWhen _when = PlanWhen.thisWeekend;
  RangeValues _budget = const RangeValues(0, 3000);
  final Set<PlanVibe> _vibes = <PlanVibe>{PlanVibe.adventurous};
  DateTime? _date;
  final _text = TextEditingController();
  AsyncValue<List<WeekendPlan>>? _result;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _plan() async {
    FocusScope.of(context).unfocus();
    final city = await ref.read(currentCityProvider.future);
    setState(() => _result = const AsyncLoading<List<WeekendPlan>>());
    final started = DateTime.now();
    final r = await ref.read(experienceRepositoryProvider).planWeekend(
          PlanRequest(
            cityId: city.id,
            who: _who,
            when: _when,
            minBudgetPaise: _budget.start.round() * 100,
            budgetPaise: _budget.end.round() * 100,
            vibes: _vibes,
            date: _date,
            freeText: _text.text.trim(),
          ),
        );
    final elapsed = DateTime.now().difference(started);
    const thinking = Duration(milliseconds: 1200);
    if (elapsed < thinking) await Future<void>.delayed(thinking - elapsed);
    if (!mounted) return;
    r.fold(
      (plans) => ref.read(planPicksProvider.notifier).remember(<String>[
        for (final p in plans)
          for (final i in p.items) i.card.experience.id,
      ]),
      (_) {},
    );
    setState(
      () => _result = r.fold(
        (v) => AsyncData<List<WeekendPlan>>(v),
        (f) => AsyncError<List<WeekendPlan>>(f, StackTrace.current),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return AppScaffold(
      hasFloatingNav: true,
      topBar: TopBar(
        title: 'Plan my day',
        showBack: result != null,
        onBack: () => setState(() => _result = null),
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.state,
        child: result == null
            ? KeyedSubtree(key: const ValueKey<String>('form'), child: _form())
            : KeyedSubtree(
                key: const ValueKey<String>('result'),
                child: AsyncView<List<WeekendPlan>>(
                  value: result,
                  onRetry: _plan,
                  skeleton: const _Thinking(),
                  isEmpty: (l) => l.isEmpty,
                  empty: EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'Nothing fits just yet',
                    message:
                        'Try a bigger budget or a different day. We only suggest sessions with open seats.',
                    actionLabel: 'Change answers',
                    onAction: () => setState(() => _result = null),
                  ),
                  builder: (context, plans) => _Plans(
                    plans: plans,
                    onAgain: () => setState(() => _result = null),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _form() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.navClearance,
      ),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Answer a few quick questions. We’ll show every relevant plan from sessions that still have seats.',
                style: AppText.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.xl),
              _Tiles<PlanWho>(
                title: 'Who’s coming?',
                value: _who,
                options: const <(PlanWho, String, IconData)>[
                  (PlanWho.solo, 'Just me', Icons.person_rounded),
                  (PlanWho.couple, 'Two of us', Icons.favorite_rounded),
                  (PlanWho.friends, 'Friends', Icons.groups_rounded),
                  (PlanWho.family, 'Family', Icons.family_restroom_rounded),
                ],
                onChanged: (v) => setState(() => _who = v),
              ),
              _Tiles<PlanWhen>(
                title: 'When?',
                value: _when,
                options: const <(PlanWhen, String, IconData)>[
                  (PlanWhen.today, 'Today', Icons.today_rounded),
                  (PlanWhen.tonight, 'Tonight', Icons.nightlight_round),
                  (PlanWhen.tomorrow, 'Tomorrow', Icons.wb_sunny_rounded),
                  (PlanWhen.thisWeekend, 'This weekend', Icons.weekend_rounded),
                  (PlanWhen.nextWeekend, 'Next weekend', Icons.event_rounded),
                  (
                    PlanWhen.custom,
                    'Choose a date',
                    Icons.edit_calendar_rounded,
                  ),
                ],
                onChanged: _selectWhen,
              ),
              Semantics(
                header: true,
                child: const Text('Budget', style: AppText.title),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${Money.format(_budget.start.round() * 100)} – ${Money.format(_budget.end.round() * 100)} per person',
                style: AppText.bodyMuted,
              ),
              RangeSlider(
                min: 0,
                max: 10000,
                divisions: 100,
                values: _budget,
                labels: RangeLabels(
                  Money.format(_budget.start.round() * 100),
                  Money.format(_budget.end.round() * 100),
                ),
                onChanged: (v) => setState(() => _budget = v),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    Money.format(_budget.start.round() * 100),
                    style: AppText.smallMuted,
                  ),
                  Text(
                    Money.format(_budget.end.round() * 100),
                    style: AppText.smallMuted,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              _MultiTiles<PlanVibe>(
                title: 'What’s the vibe?',
                options: const <(PlanVibe, String, IconData)>[
                  (PlanVibe.chill, 'Chill', Icons.spa_rounded),
                  (PlanVibe.adventurous, 'Adventurous', Icons.terrain_rounded),
                  (PlanVibe.foodie, 'Foodie', Icons.ramen_dining_rounded),
                  (PlanVibe.culture, 'Culture', Icons.account_balance_rounded),
                  (PlanVibe.outdoors, 'Outdoors', Icons.park_rounded),
                  (PlanVibe.nightlife, 'Nightlife', Icons.nightlife_rounded),
                  (PlanVibe.creative, 'Creative', Icons.palette_rounded),
                  (
                    PlanVibe.wellness,
                    'Wellness',
                    Icons.self_improvement_rounded,
                  ),
                  (
                    PlanVibe.heritage,
                    'Heritage',
                    Icons.history_edu_rounded,
                  ),
                ],
                selected: _vibes,
                onChanged: (v) => setState(() {
                  if (!_vibes.add(v)) _vibes.remove(v);
                }),
              ),
              AppTextField(
                label: 'Anything else? (optional)',
                controller: _text,
                hint: 'e.g. no early mornings, one of us is vegetarian',
                maxLines: 2,
                minLines: 1,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Plan it',
                variant: AppButtonVariant.sun,
                icon: Icons.auto_awesome_rounded,
                onPressed: _plan,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selectWhen(PlanWhen value) async {
    if (value != PlanWhen.custom) {
      setState(() => _when = value);
      return;
    }
    final chosen = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _date ?? DateTime.now(),
    );
    if (!mounted || chosen == null) return;
    setState(() {
      _when = PlanWhen.custom;
      _date = chosen;
    });
  }
}

class _Tiles<T> extends StatelessWidget {
  const _Tiles({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T value;
  final List<(T, String, IconData)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: AppText.title)),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, c) {
              final minTile = MediaQuery.textScalerOf(context).scale(150);
              final cols = (c.maxWidth ~/ minTile).clamp(2, options.length);
              final w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.md,
                children: <Widget>[
                  for (final (v, label, icon) in options)
                    SizedBox(
                      width: w,
                      child: Semantics(
                        button: true,
                        selected: v == value,
                        label: label,
                        child: InkWell(
                          onTap: () => onChanged(v),
                          borderRadius: AppRadii.mdR,
                          child: AnimatedContainer(
                            duration: AppDurations.state,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: v == value
                                  ? AppColors.sun
                                  : AppColors.surface,
                              borderRadius: AppRadii.mdR,
                              border: Border.all(
                                color:
                                    v == value ? AppColors.ink : AppColors.line,
                                width: AppSizes.outline,
                              ),
                              boxShadow:
                                  v == value ? AppShadows.pop : AppShadows.none,
                            ),
                            child: Row(
                              children: <Widget>[
                                AppIcon(
                                  icon,
                                  color: AppColors.ink,
                                  size: AppSizes.iconMd,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      label,
                                      style: AppText.small.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MultiTiles<T> extends StatelessWidget {
  const _MultiTiles({
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final List<(T, String, IconData)> options;
  final Set<T> selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: AppText.title)),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, c) {
              final minTile = MediaQuery.textScalerOf(context).scale(150);
              final cols = (c.maxWidth ~/ minTile).clamp(2, options.length);
              final w = (c.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.md,
                children: <Widget>[
                  for (final (v, label, icon) in options)
                    SizedBox(
                      width: w,
                      child: InkWell(
                        onTap: () => onChanged(v),
                        borderRadius: AppRadii.mdR,
                        child: AnimatedContainer(
                          duration: AppDurations.state,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: selected.contains(v)
                                ? AppColors.sun
                                : AppColors.surface,
                            borderRadius: AppRadii.mdR,
                            border: Border.all(
                              color: selected.contains(v)
                                  ? AppColors.ink
                                  : AppColors.line,
                              width: AppSizes.outline,
                            ),
                            boxShadow: selected.contains(v)
                                ? AppShadows.pop
                                : AppShadows.none,
                          ),
                          child: Row(
                            children: <Widget>[
                              AppIcon(
                                icon,
                                color: AppColors.ink,
                                size: AppSizes.iconMd,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    label,
                                    style: AppText.small.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Thinking extends StatefulWidget {
  const _Thinking();

  @override
  State<_Thinking> createState() => _ThinkingState();
}

class _ThinkingState extends State<_Thinking>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  static const List<String> _steps = <String>[
    'Checking open sessions…',
    'Matching your vibe…',
    'Balancing your budget…',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_c.isAnimating)
      unawaited(_c.repeat());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        label: 'Planning your weekend',
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < 3; i++)
                    Container(
                      margin: const EdgeInsets.all(AppSpacing.xs),
                      width: 14,
                      height: 14,
                      transform: Matrix4.translationValues(
                        0,
                        -8 *
                            math
                                .sin((_c.value * 2 * math.pi) + i * 0.9)
                                .clamp(0, 1),
                        0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sun,
                        shape: BoxShape.circle,
                        border: Border.all(width: AppSizes.outline),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                _steps[(_c.value * _steps.length).floor().clamp(
                      0,
                      _steps.length - 1,
                    )],
                style: AppText.smallMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plans extends ConsumerWidget {
  const _Plans({required this.plans, required this.onAgain});

  final List<WeekendPlan> plans;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.navClearance,
      ),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (i, p) in plans.indexed)
                StaggerIn(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: AppCard(
                      pop: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Sticker('Plan ${i + 1}'),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(child: Text(p.title, style: AppText.h3)),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(p.summary, style: AppText.smallMuted),
                          const SizedBox(height: AppSpacing.md),
                          for (final item in p.items)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: InkWell(
                                borderRadius: AppRadii.mdR,
                                onTap: () => context.push(
                                  Routes.experience(item.card.experience.slug),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        ExperienceImage(
                                          url: item.card.coverImage,
                                          categoryId: item.card.category.id,
                                          alt: item.card.experience.title,
                                          width: 58,
                                          height: 58,
                                          borderRadius: AppRadii.mdR,
                                          cacheWidth: 200,
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                item.card.experience.title,
                                                style: AppText.bodyStrong,
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.xxs,
                                              ),
                                              Text(
                                                '${item.slot.slot.startsAt.dayTime} · ${Money.format(item.slot.deal?.dealPricePaise ?? item.card.experience.pricePaise)}',
                                                style: AppText.caption,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      'Why: ${item.reason}',
                                      style: AppText.small,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: AppButton(
                                        label: 'Book',
                                        variant: AppButtonVariant.sun,
                                        size: AppButtonSize.small,
                                        expand: false,
                                        onPressed: () => openCheckout(
                                          context,
                                          ref,
                                          item.slot.slot.id,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const Divider(color: AppColors.divider),
                          KeyValueRow(
                            label: 'Per person',
                            value: Money.format(p.totalPerPersonPaise),
                            emphasis: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              AppButton.secondary(
                label: 'Change my answers',
                icon: Icons.tune_rounded,
                onPressed: onAgain,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
