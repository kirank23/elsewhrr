import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import 'admin_page.dart';

/// Build a city quest: pick experiences, completion rule, badge and reward.
class AdminQuestBuilderScreen extends ConsumerStatefulWidget {
  const AdminQuestBuilderScreen({super.key});

  @override
  ConsumerState<AdminQuestBuilderScreen> createState() => _AdminQuestBuilderScreenState();
}

class _AdminQuestBuilderScreenState extends ConsumerState<AdminQuestBuilderScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  String? _cityId;
  final Set<String> _picked = <String>{};
  QuestRule _rule = QuestRule.all;
  int _required = 2;
  int _weeks = 4;
  BadgeCategory _category = BadgeCategory.food;
  BadgeTier _tier = BadgeTier.silver;
  int _xp = 300;
  String? _promoId;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _create(String cityId) async {
    final now = ref.read(clockProvider).now();
    final start = startOfIstDay(now);
    setState(() => _busy = true);
    final r = await ref
        .read(adminRepositoryProvider)
        .createQuest(
          name: _name.text.trim(),
          cityId: cityId,
          description: _desc.text.trim(),
          startsAt: start,
          endsAt: start.add(Duration(days: _weeks * 7)),
          experienceIds: _picked.toList(),
          rule: _rule,
          requiredCount: _rule == QuestRule.all ? _picked.length : _required,
          badgeCategory: _category,
          badgeTier: _tier,
          rewardPromoId: _promoId,
          xpReward: _xp,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((q) {
      Toast.show(context, '“${q.name}” is live', kind: ToastKind.success, actionLabel: 'View', onAction: () => context.push(Routes.quest(q.id)));
      setState(() {
        _name.clear();
        _desc.clear();
        _picked.clear();
      });
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final cityId = _cityId ?? (cities.isEmpty ? null : cities.first.id);
    final exps = cityId == null ? null : ref.watch(cityExperiencesProvider(cityId));
    final promos = (ref.watch(adminPromosProvider).value ?? const <PromoStatsVm>[]).where((p) => p.promo.isActive).toList();
    final needed = _rule == QuestRule.all ? _picked.length : _required.clamp(1, _picked.isEmpty ? 1 : _picked.length);
    final cityName = cities.where((c) => c.id == cityId).firstOrNull?.name;
    final flags = ref.watch(flagsProvider).value ?? const <String, bool>{};
    return AdminPage(
      title: 'Quests',
      body: AdminBody(
        children: <Widget>[
          const AdminSection(title: 'Games at launch', note: 'Off until bookings are regular. Turning one on brings it back everywhere in the app.'),
          SettingsGroup(
            children: <Widget>[
              const ToggleRow(title: 'Quests and month streaks', subtitle: 'Always on at launch.', value: true, onChanged: null, icon: Icons.flag_outlined),
              for (final g in LaterGame.values)
                ToggleRow(
                  title: g.title,
                  subtitle: g.description,
                  value: LaterGame.on(flags, g),
                  onChanged: (v) =>
                      adminAction(context, () => ref.read(adminRepositoryProvider).setFeatureFlag(g.key, v), v ? '${g.title} is on' : '${g.title} is off'),
                ),
            ],
          ),
          const AdminSection(title: 'New quest'),
          LayoutBuilder(
            builder: (context, c) {
              final form = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppTextField(label: 'Quest name', controller: _name, hint: 'e.g. Old Pune Food Trail', onChanged: (_) => setState(() {})),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(label: 'Description', controller: _desc, maxLines: 3, minLines: 2),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('City', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final c in cities)
                        AppChip(
                          label: c.name,
                          selected: c.id == cityId,
                          onTap: () => setState(() {
                            _cityId = c.id;
                            _picked.clear();
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Experiences (${_picked.length} picked)', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  if (exps != null)
                    AsyncView<List<ExperienceCardVm>>(
                      value: exps,
                      onRetry: () => ref.invalidate(cityExperiencesProvider(cityId!)),
                      skeleton: const SkeletonList(count: 3, withAvatar: false),
                      isEmpty: (l) => l.isEmpty,
                      empty: const EmptyState(
                        compact: true,
                        icon: Icons.explore_off_outlined,
                        title: 'No live experiences in this city',
                        message: 'Pick another city.',
                      ),
                      builder: (context, list) => Column(
                        children: <Widget>[
                          for (final e in list)
                            CheckboxListTile(
                              value: _picked.contains(e.experience.id),
                              onChanged: (v) => setState(() => v! ? _picked.add(e.experience.id) : _picked.remove(e.experience.id)),
                              title: Text(e.experience.title, style: AppText.body),
                              subtitle: Text('${e.category.name} · ${Money.format(e.experience.pricePaise)}', style: AppText.caption),
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('To complete', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      AppChip(label: 'Do all of them', selected: _rule == QuestRule.all, onTap: () => setState(() => _rule = QuestRule.all)),
                      AppChip(label: 'Do any…', selected: _rule == QuestRule.anyN, onTap: () => setState(() => _rule = QuestRule.anyN)),
                      if (_rule == QuestRule.anyN) ...<Widget>[
                        AppIconButton(icon: Icons.remove_rounded, label: 'Fewer', onPressed: _required <= 1 ? null : () => setState(() => _required--)),
                        Text('$_required', style: AppText.title),
                        AppIconButton(
                          icon: Icons.add_rounded,
                          label: 'More',
                          onPressed: _required >= _picked.length ? null : () => setState(() => _required++),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Runs for', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final w in <int>[2, 4, 8, 12]) AppChip(label: '$w weeks', selected: _weeks == w, onTap: () => setState(() => _weeks = w)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Badge', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final c in BadgeCategory.values)
                        AppChip(label: c.name[0].toUpperCase() + c.name.substring(1), selected: _category == c, onTap: () => setState(() => _category = c)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final t in BadgeTier.values)
                        AppChip(label: t.name[0].toUpperCase() + t.name.substring(1), selected: _tier == t, onTap: () => setState(() => _tier = t)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Reward', style: AppText.title),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final x in <int>[150, 300, 500]) AppChip(label: '+$x XP', selected: _xp == x, onTap: () => setState(() => _xp = x)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      AppChip(label: 'No promo', selected: _promoId == null, onTap: () => setState(() => _promoId = null)),
                      for (final p in promos)
                        AppChip(label: p.promo.code, selected: _promoId == p.promo.id, onTap: () => setState(() => _promoId = p.promo.id)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: 'Publish quest',
                    loading: _busy,
                    onPressed: _busy || cityId == null || _name.text.trim().length < 3 || _picked.length < 2 ? null : () => _create(cityId),
                  ),
                ],
              );
              final preview = AppCard(
                child: Column(
                  children: <Widget>[
                    const Text('Preview', style: AppText.overline),
                    const SizedBox(height: AppSpacing.md),
                    BadgeMedal(
                      category: _category,
                      tier: _tier,
                      label: _name.text.trim().isEmpty ? 'Quest badge' : _name.text.trim(),
                      city: cityName,
                      size: 120,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(_name.text.trim().isEmpty ? 'Your quest' : _name.text.trim(), style: AppText.title, textAlign: TextAlign.center),
                    Text(
                      _picked.isEmpty ? 'Pick at least 2 experiences' : 'Complete $needed of ${_picked.length} in $_weeks weeks · +$_xp XP',
                      style: AppText.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
              if (c.maxWidth < 760) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    preview,
                    const SizedBox(height: AppSpacing.lg),
                    form,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 3, child: form),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(flex: 2, child: preview),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
