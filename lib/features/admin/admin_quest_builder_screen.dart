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
import '../common/travel.dart';
import '../passport/domain/area_progress.dart';
import '../passport/passport_providers.dart';
import '../passport/ui/prize_badge.dart';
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

  /// An area just added goes to the top, ready for its first quest.
  String? _newId;

  Future<void> _area(City city, {Area? area}) async {
    final saved = await BottomSheetX.show<Area>(
      context,
      title: area == null ? 'New area in ${city.name}' : 'Edit ${area.name}',
      builder: (_) => _AreaForm(city: city, area: area),
    );
    if (saved == null || !mounted) return;
    setState(() {
      _openId = saved.id;
      if (area == null) _newId = saved.id;
    });
    Toast.show(context, area == null ? '${saved.name} added. Now add its first quest.' : 'Area saved', kind: ToastKind.success);
  }

  Future<void> _edit(AdminAreaVm vm, {AreaQuestRow? quest, Experience? from}) => BottomSheetX.show<void>(
    context,
    title: quest == null ? 'New quest in ${vm.area.name}' : 'Edit quest',
    fullHeight: true,
    builder: (_) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxxl),
      child: _QuestForm(area: vm, quest: quest, from: from),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(flagsProvider).value ?? const <String, bool>{};
    final city = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.slug == 'mumbai').firstOrNull;
    final areas = city == null ? const AsyncLoading<List<AdminAreaVm>>() : ref.watch(adminAreasProvider(city.id));
    return AdminPage(
      title: 'Sidequests and games',
      body: AdminBody(
        children: <Widget>[
          const AdminSection(title: 'Games at launch', note: 'Turning one on brings it back everywhere in the app.'),
          SettingsGroup(
            children: <Widget>[
              const ToggleRow(title: 'Area quests', subtitle: 'Always on at launch.', value: true, onChanged: null, icon: Icons.map_outlined),
              for (final g in LaterGame.values)
                ToggleRow(
                  title: g.title,
                  subtitle: g.description,
                  value: LaterGame.on(flags, g),
                  onChanged: (v) =>
                      adminAction(context, () => ref.read(adminRepositoryProvider).setFeatureFlag(g.key, v), v ? '${g.title} is on' : '${g.title} is off'),
                ),
              ToggleRow(
                title: 'India view in Sidequests',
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
          const AdminSection(title: 'Quests and stamps', note: 'How many quests each stamp takes, in every area.'),
          const _RulesCard(),
          const AdminSection(
            title: 'Areas in Mumbai',
            note: 'Add an area, then put quests in it. It says “Coming soon” until it has one that can be done all year.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(label: 'Add an area', icon: Icons.add_rounded, expand: false, onPressed: city == null ? null : () => _area(city)),
          ),
          const SizedBox(height: AppSpacing.md),
          AsyncView<List<AdminAreaVm>>(
            value: areas,
            onRetry: () => city == null ? ref.invalidate(citiesProvider) : ref.invalidate(adminAreasProvider(city.id)),
            skeleton: const SkeletonList(count: 6, withAvatar: false),
            builder: (context, list) => Column(
              children: <Widget>[
                for (final vm in <AdminAreaVm>[...list.where((v) => v.area.id == _newId), ...list.where((v) => v.area.id != _newId)])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _AreaCard(
                      vm: vm,
                      open: vm.area.id == _openId,
                      onToggle: () => setState(() => _openId = vm.area.id == _openId ? null : vm.area.id),
                      onEdit: ({quest, from}) => _edit(vm, quest: quest, from: from),
                      onEditArea: vm.area.lat == null || city == null ? null : () => _area(city, area: vm.area),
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

/// The number of quests behind each stamp, and behind opening an area.
class _RulesCard extends ConsumerStatefulWidget {
  const _RulesCard();

  @override
  ConsumerState<_RulesCard> createState() => _RulesCardState();
}

class _RulesCardState extends ConsumerState<_RulesCard> {
  /// Bronze, silver, gold, and quests to open an area. Null until changed.
  List<int>? _edited;
  bool _busy = false;

  static const List<String> _labels = <String>['Bronze after', 'Silver after', 'Gold after', 'An area opens with'];

  Future<void> _save(List<int> v, PassportRules now) async {
    if (v[0] < now.bronzeAt || v[1] < now.silverAt || v[2] < now.goldAt) {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Make stamps easier?',
        message: 'Everyone who already has enough quests gets the stamp at once, and the reward for gold.',
        confirmLabel: 'Change it',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    final ok = await adminAction(
      context,
      () => ref.read(adminRepositoryProvider).savePassportRules(bronzeAt: v[0], silverAt: v[1], goldAt: v[2], questsToOpen: v[3]),
      'Saved for every area',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _edited = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<PassportRules>(
      value: ref.watch(adminPassportRulesProvider),
      onRetry: () => ref.invalidate(adminPassportRulesProvider),
      skeleton: const SkeletonList(count: 2, withAvatar: false),
      builder: (context, rules) {
        final saved = <int>[rules.bronzeAt, rules.silverAt, rules.goldAt, rules.minNonSeasonal];
        final v = _edited ?? saved;
        void change(int i, int by) => setState(() => _edited = <int>[...v]..[i] = v[i] + by);
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (i, label) in _labels.indexed)
                Row(
                  children: <Widget>[
                    if (i < 3) ...<Widget>[PrizeBadge(Tier.values[i + 1], size: 34), const SizedBox(width: AppSpacing.sm)],
                    Expanded(child: Text('$label ${v[i]} ${v[i] == 1 ? 'quest' : 'quests'}', style: AppText.bodyStrong)),
                    AppIconButton(icon: Icons.remove_rounded, label: '$label, one fewer', onPressed: v[i] <= 1 ? null : () => change(i, -1)),
                    AppIconButton(icon: Icons.add_rounded, label: '$label, one more', onPressed: v[i] >= PassportRules.maxGold ? null : () => change(i, 1)),
                  ],
                ),
              if (_edited != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                AppButton(label: 'Save numbers', loading: _busy, onPressed: _busy ? null : () => _save(v, rules)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AreaCard extends ConsumerWidget {
  const _AreaCard({required this.vm, required this.open, required this.onToggle, required this.onEdit, this.onEditArea});

  final AdminAreaVm vm;
  final bool open;
  final VoidCallback onToggle;
  final void Function({AreaQuestRow? quest, Experience? from}) onEdit;

  /// Only for areas added here; the rest come from the map file.
  final VoidCallback? onEditArea;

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
            trailing: AppIcon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            onTap: onToggle,
          ),
          if (open) ...<Widget>[
            ToggleRow(
              title: 'Open when it has an activity',
              subtitle: vm.opensItself ? (vm.isOpen ? 'Open to customers now.' : 'Waiting for its first quest.') : 'Held back: it stays “Coming soon”.',
              value: vm.opensItself,
              onChanged: (v) => adminAction(
                context,
                () => ref.read(adminRepositoryProvider).setAreaOpen(vm.area.id, v),
                v ? '${vm.area.name} opens when it has an activity' : '${vm.area.name} is coming soon',
              ),
            ),
            for (final q in vm.quests)
              AdminRow(
                title: '${q.sortOrder}. ${q.title}',
                subtitle: <String>[_kindNames[q.kind]!, if (q.experienceId != null) vm.listings[q.experienceId] ?? '', if (!q.isLive) 'Retired'].join(' · '),
                trailing: const AppIcon(Icons.edit_outlined, size: AppSizes.iconMd),
                onTap: () => onEdit(quest: q),
              ),
            for (final e in vm.offMap)
              AdminRow(
                title: e.title,
                subtitle: 'Live listing here, not on the map yet',
                trailing: const AppIcon(Icons.add_location_alt_outlined, size: AppSizes.iconMd),
                onTap: () => onEdit(from: e),
              ),
            Padding(
              padding: AppSpacing.cardInsets,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  AppButton(label: 'Add a quest', icon: Icons.add_rounded, expand: false, onPressed: onEdit),
                  if (onEditArea != null) AppButton.secondary(label: 'Edit area', expand: false, onPressed: onEditArea),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AreaForm extends ConsumerStatefulWidget {
  const _AreaForm({required this.city, this.area});

  final City city;
  final Area? area;

  @override
  ConsumerState<_AreaForm> createState() => _AreaFormState();
}

class _AreaFormState extends ConsumerState<_AreaForm> {
  late final _name = TextEditingController(text: widget.area?.name);
  late final _short = TextEditingController(text: widget.area?.shortName);
  late final _about = TextEditingController(text: widget.area?.description);
  late final _lat = TextEditingController(text: widget.area?.lat?.toString());
  late final _lng = TextEditingController(text: widget.area?.lng?.toString());
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[_name, _short, _about, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final lat = double.tryParse(_lat.text.trim()), lng = double.tryParse(_lng.text.trim());
    if (lat == null || lng == null) return setState(() => _error = 'Enter the latitude and longitude of its middle.');
    final map = ref.read(cityMapProvider(widget.city.slug)).value;
    if (map != null && !map.covers(lat, lng)) return setState(() => _error = 'That place is off the ${widget.city.name} map.');
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref
        .read(adminRepositoryProvider)
        .saveArea(id: widget.area?.id, cityId: widget.city.id, name: _name.text, shortName: _short.text, description: _about.text, lat: lat, lng: lng);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((a) => Navigator.of(context).pop(a), (f) => setState(() => _error = f.message));
  }

  @override
  Widget build(BuildContext context) {
    // Loaded now, so the place can be checked on save.
    ref.watch(cityMapProvider(widget.city.slug));
    final number = <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp('[0-9.-]'))];
    const keys = TextInputType.numberWithOptions(decimal: true, signed: true);
    const gap = SizedBox(height: AppSpacing.md);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(label: 'Area name', controller: _name, hint: 'e.g. Kala Ghoda'),
            gap,
            AppTextField(label: 'Short name for the map (optional)', controller: _short),
            gap,
            AppTextField(label: 'About it (optional)', controller: _about),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: AppTextField(label: 'Latitude', controller: _lat, hint: '18.9286', keyboardType: keys, inputFormatters: number),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(label: 'Longitude', controller: _lng, hint: '72.8327', keyboardType: keys, inputFormatters: number),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text('In Google Maps, press and hold on the middle of the area to copy these.', style: AppText.caption),
            if (_error != null) ...<Widget>[gap, Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))],
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Save area', loading: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}

class _QuestForm extends ConsumerStatefulWidget {
  const _QuestForm({required this.area, this.quest, this.from});

  final AdminAreaVm area;
  final AreaQuestRow? quest;

  /// A listing to fill a new quest in from.
  final Experience? from;

  @override
  ConsumerState<_QuestForm> createState() => _QuestFormState();
}

class _QuestFormState extends ConsumerState<_QuestForm> {
  late final _title = TextEditingController(text: widget.quest?.title ?? widget.from?.title);
  late final _meta = TextEditingController(text: widget.quest?.meta);
  late final _lat = TextEditingController(text: (widget.quest?.lat ?? _from?.lat)?.toString());
  late final _lng = TextEditingController(text: (widget.quest?.lng ?? _from?.lng)?.toString());
  late final _radius = TextEditingController(text: '${widget.quest?.radiusM ?? 150}');

  /// Where the listing meets. Listings whose host only named the place still
  /// have the middle of the city, which would put the pin in the wrong spot.
  ({double lat, double lng})? get _from {
    final e = widget.from;
    if (e == null) return null;
    final city = (ref.read(citiesProvider).value ?? const <City>[]).where((c) => c.id == e.cityId).firstOrNull;
    return city == null || !isPlaced(e, city) ? null : (lat: e.meetingLat, lng: e.meetingLng);
  }

  late AreaQuestKind _kind = widget.quest?.kind ?? AreaQuestKind.booked;
  late final Set<int> _months = <int>{...?widget.quest?.seasonMonths};
  late String? _listing = widget.quest?.experienceId ?? widget.from?.id;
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
