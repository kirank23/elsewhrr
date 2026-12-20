import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ids.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import 'admin_page.dart';

const Map<AreaQuestKind, String> _kindNames = <AreaQuestKind, String>{
  AreaQuestKind.booked: 'Booked',
  AreaQuestKind.selfGuided: 'Self-guided',
  AreaQuestKind.seasonal: 'Seasonal',
  AreaQuestKind.social: 'With friends',
};

/// The Passport's areas and their quests, and the switches for later games.
class AdminQuestBuilderScreen extends ConsumerStatefulWidget {
  const AdminQuestBuilderScreen({super.key});

  @override
  ConsumerState<AdminQuestBuilderScreen> createState() => _AdminQuestBuilderScreenState();
}

class _AdminQuestBuilderScreenState extends ConsumerState<AdminQuestBuilderScreen> {
  String? _openId;

  Future<void> _edit(AdminAreaVm vm, [AreaQuestRow? quest]) => BottomSheetX.show<void>(
    context,
    title: quest == null ? 'New quest in ${vm.area.name}' : 'Edit quest',
    fullHeight: true,
    builder: (_) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxxl),
      child: _QuestForm(area: vm, quest: quest),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(flagsProvider).value ?? const <String, bool>{};
    final city = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.slug == 'mumbai').firstOrNull;
    final areas = city == null ? const AsyncLoading<List<AdminAreaVm>>() : ref.watch(adminAreasProvider(city.id));
    return AdminPage(
      title: 'Passport and games',
      body: AdminBody(
        children: <Widget>[
          const AdminSection(title: 'Games at launch', note: 'Turning one on brings it back everywhere in the app.'),
          SettingsGroup(
            children: <Widget>[
              const ToggleRow(title: 'Area quests and month streaks', subtitle: 'Always on at launch.', value: true, onChanged: null, icon: Icons.map_outlined),
              for (final g in LaterGame.values)
                ToggleRow(
                  title: g.title,
                  subtitle: g.description,
                  value: LaterGame.on(flags, g),
                  onChanged: (v) =>
                      adminAction(context, () => ref.read(adminRepositoryProvider).setFeatureFlag(g.key, v), v ? '${g.title} is on' : '${g.title} is off'),
                ),
              ToggleRow(
                title: 'India view in Passport',
                subtitle: 'Shows the Mumbai and India switch. For when a second city opens.',
                value: flags['passport_india_view'] ?? false,
                onChanged: (v) => adminAction(
                  context,
                  () => ref.read(adminRepositoryProvider).setFeatureFlag('passport_india_view', v),
                  v ? 'India view is on' : 'India view is off',
                ),
              ),
            ],
          ),
          const AdminSection(title: 'Areas in Mumbai', note: 'An area opens once it has enough live quests that can be done all year.'),
          AsyncView<List<AdminAreaVm>>(
            value: areas,
            onRetry: () => city == null ? ref.invalidate(citiesProvider) : ref.invalidate(adminAreasProvider(city.id)),
            skeleton: const SkeletonList(count: 6, withAvatar: false),
            builder: (context, list) => Column(
              children: <Widget>[
                for (final vm in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _AreaCard(
                      vm: vm,
                      open: vm.area.id == _openId,
                      onToggle: () => setState(() => _openId = vm.area.id == _openId ? null : vm.area.id),
                      onEdit: (q) => _edit(vm, q),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaCard extends ConsumerWidget {
  const _AreaCard({required this.vm, required this.open, required this.onToggle, required this.onEdit});

  final AdminAreaVm vm;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<AreaQuestRow?> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = vm.quests.where((q) => q.isLive).length;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AdminRow(
            title: vm.area.name,
            subtitle: '$live live ${live == 1 ? 'quest' : 'quests'}',
            pills: <Widget>[
              StatusPill(label: vm.isOpen ? 'Open' : 'Coming soon', color: vm.isOpen ? AppColors.greenLight : AppColors.mapSoon, textColor: AppColors.ink),
            ],
            trailing: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            onTap: onToggle,
          ),
          if (open) ...<Widget>[
            ToggleRow(
              title: 'Open to customers',
              value: vm.isOpen,
              onChanged: (v) => adminAction(
                context,
                () => ref.read(adminRepositoryProvider).setAreaOpen(vm.area.id, v),
                v ? '${vm.area.name} is open' : '${vm.area.name} is closed',
              ),
            ),
            for (final q in vm.quests)
              AdminRow(
                title: '${q.sortOrder}. ${q.title}',
                subtitle: <String>[_kindNames[q.kind]!, if (q.experienceId != null) vm.listings[q.experienceId] ?? '', if (!q.isLive) 'Retired'].join(' · '),
                trailing: const Icon(Icons.edit_outlined, size: AppSizes.iconMd),
                onTap: () => onEdit(q),
              ),
            Padding(
              padding: AppSpacing.cardInsets,
              child: AppButton.secondary(label: 'Add a quest', icon: Icons.add_rounded, onPressed: () => onEdit(null)),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestForm extends ConsumerStatefulWidget {
  const _QuestForm({required this.area, this.quest});

  final AdminAreaVm area;
  final AreaQuestRow? quest;

  @override
  ConsumerState<_QuestForm> createState() => _QuestFormState();
}

class _QuestFormState extends ConsumerState<_QuestForm> {
  late final _title = TextEditingController(text: widget.quest?.title);
  late final _meta = TextEditingController(text: widget.quest?.meta);
  late final _lat = TextEditingController(text: widget.quest?.lat?.toString());
  late final _lng = TextEditingController(text: widget.quest?.lng?.toString());
  late final _radius = TextEditingController(text: '${widget.quest?.radiusM ?? 150}');
  late AreaQuestKind _kind = widget.quest?.kind ?? AreaQuestKind.booked;
  late final Set<int> _months = <int>{...?widget.quest?.seasonMonths};
  late String? _listing = widget.quest?.experienceId;
  late bool _live = widget.quest?.isLive ?? true;
  bool _busy = false;

  static const List<String> _monthNames = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  void dispose() {
    for (final c in <TextEditingController>[_title, _meta, _lat, _lng, _radius]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canBook => _kind == AreaQuestKind.booked || _kind == AreaQuestKind.seasonal;

  Future<void> _save() async {
    final quests = widget.area.quests;
    final row = AreaQuestRow(
      id: widget.quest?.id ?? Ids.uuid(),
      areaId: widget.area.area.id,
      kind: _kind,
      title: _title.text,
      meta: _meta.text,
      experienceId: _canBook ? _listing : null,
      lat: double.tryParse(_lat.text.trim()),
      lng: double.tryParse(_lng.text.trim()),
      radiusM: int.tryParse(_radius.text.trim()) ?? 0,
      seasonMonths: _kind == AreaQuestKind.seasonal ? (_months.toList()..sort()) : null,
      sortOrder: widget.quest?.sortOrder ?? quests.fold<int>(0, (n, q) => q.sortOrder > n ? q.sortOrder : n) + 1,
      isLive: _live,
    );
    setState(() => _busy = true);
    final ok = await adminAction(context, () => ref.read(adminRepositoryProvider).saveAreaQuest(row), 'Quest saved');
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final number = <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp('[0-9.-]'))];
    final listings = ref.watch(cityExperiencesProvider(widget.area.area.cityId)).value ?? const <ExperienceCardVm>[];
    const gap = SizedBox(height: AppSpacing.lg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(label: 'Title', controller: _title, hint: 'e.g. Farsan trail'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Short details', controller: _meta, hint: 'e.g. 2 hrs · from ₹499'),
        gap,
        const Text('Kind', style: AppText.title),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[for (final e in _kindNames.entries) AppChip(label: e.value, selected: _kind == e.key, onTap: () => setState(() => _kind = e.key))],
        ),
        if (_kind == AreaQuestKind.seasonal) ...<Widget>[
          gap,
          const Text('Months', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (int m = 1; m <= 12; m++)
                AppChip(
                  label: _monthNames[m - 1],
                  selected: _months.contains(m),
                  onTap: () => setState(() => _months.contains(m) ? _months.remove(m) : _months.add(m)),
                ),
            ],
          ),
        ],
        if (_canBook) ...<Widget>[
          gap,
          const Text('Experience to book', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              AppChip(label: 'None yet', selected: _listing == null, onTap: () => setState(() => _listing = null)),
              for (final e in listings)
                AppChip(label: e.experience.title, selected: _listing == e.experience.id, onTap: () => setState(() => _listing = e.experience.id)),
            ],
          ),
        ],
        if (_kind != AreaQuestKind.social) ...<Widget>[
          gap,
          const Text('Place', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Latitude', controller: _lat, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: number),
          const SizedBox(height: AppSpacing.md),
          AppTextField(label: 'Longitude', controller: _lng, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: number),
          const SizedBox(height: AppSpacing.md),
          AppTextField(label: 'Check-in distance in metres', controller: _radius, keyboardType: TextInputType.number, inputFormatters: number),
        ],
        gap,
        ToggleRow(title: 'Live', subtitle: 'Retired quests stay counted for people who did them.', value: _live, onChanged: (v) => setState(() => _live = v)),
        gap,
        AppButton(label: 'Save quest', loading: _busy, onPressed: _busy ? null : _save),
      ],
    );
  }
}
