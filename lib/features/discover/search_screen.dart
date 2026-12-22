import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/repositories/experience_repository.dart' show ExperienceQuery, PlanWho;
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/travel.dart';
import 'explore_state.dart';

enum _Step { where, when, who }

/// Where, when and who, one open at a time. Opened from Explore, it goes on
/// to the results. Opened from the results with [initial], it hands the new
/// search back instead.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.query = '', this.initial, this.onDone});

  /// Typed into "What or where?" to start with.
  final String query;
  final ExploreSearch? initial;

  /// Null opens the results.
  final ValueChanged<ExploreSearch>? onDone;

  /// Edits [current] as a full-screen page. Null when closed.
  static Future<ExploreSearch?> edit(BuildContext context, ExploreSearch current) =>
      Navigator.of(context, rootNavigator: true).push<ExploreSearch>(
        MaterialPageRoute<ExploreSearch>(
          fullscreenDialog: true,
          builder: (ctx) => SearchScreen(
            initial: current,
            onDone: (s) => Navigator.of(ctx).pop(s),
          ),
        ),
      );

  /// Grows the search out of [origin], the pill it was opened from. Null
  /// when closed.
  static Future<ExploreSearch?> open(BuildContext context, Rect origin) {
    final instant = MediaQuery.disableAnimationsOf(context);
    return Navigator.of(context, rootNavigator: true).push<ExploreSearch>(
      PageRouteBuilder<ExploreSearch>(
        transitionDuration: instant ? Duration.zero : AppDurations.page,
        reverseTransitionDuration: instant ? Duration.zero : AppDurations.state,
        pageBuilder: (ctx, _, _) => SearchScreen(onDone: (s) => Navigator.of(ctx).pop(s)),
        transitionsBuilder: (ctx, animation, _, child) => _Expand(animation: animation, origin: origin, child: child),
      ),
    );
  }

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

/// The page, clipped to a rounded box that grows from [origin] to the screen.
class _Expand extends StatelessWidget {
  const _Expand({required this.animation, required this.origin, required this.child});

  final Animation<double> animation;
  final Rect origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: animation, curve: AppDurations.enter, reverseCurve: AppDurations.exit);
    return LayoutBuilder(
      builder: (context, c) {
        final full = Offset.zero & c.biggest;
        return AnimatedBuilder(
          animation: curve,
          builder: (context, _) {
            final t = curve.value;
            final rect = Rect.lerp(origin, full, t)!;
            return Stack(
              children: <Widget>[
                Positioned.fill(child: ColoredBox(color: AppColors.scrim.withValues(alpha: 0.5 * (1 - t)))),
                Positioned.fromRect(
                  rect: rect,
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(lerpDouble(AppRadii.pill, 0, t)!.clamp(0, rect.shortestSide / 2)),
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minWidth: full.width,
                      maxWidth: full.width,
                      minHeight: full.height,
                      maxHeight: full.height,
                      child: Opacity(opacity: Curves.easeIn.transform(t.clamp(0, 1)), child: child),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _text = TextEditingController(text: widget.query);
  late _Step _step = widget.initial == null ? _Step.where : _Step.when;
  late ExploreSearch? _where = widget.initial;
  late DateTime? _date = widget.initial?.date;
  late bool _weekend = widget.initial?.weekend ?? false;
  late int _guests = widget.initial?.guests ?? 1;
  PlanWho? _who;
  bool _locating = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  DateTime get _today => ref.read(clockProvider).now().istDate;

  void _pickWhere(ExploreSearch s) {
    FocusScope.of(context).unfocus();
    setState(() {
      _where = s;
      _text.clear();
      _step = _Step.when;
    });
  }

  Future<void> _nearby(City city) async {
    if (_locating) return;
    if (ref.read(sharedPositionProvider) == null) {
      setState(() => _locating = true);
      final problem = await ref.read(sharedPositionProvider.notifier).find();
      if (!mounted) return;
      setState(() => _locating = false);
      if (problem != null) return Toast.show(context, problem, kind: ToastKind.error);
    }
    _pickWhere(ExploreSearch(cityId: city.id, cityName: city.name, nearby: true));
  }

  /// Looks for an activity, type or host by name, in the whole city.
  Future<void> _pickText(String text) async {
    final c = await ref.read(currentCityProvider.future);
    if (mounted) _pickWhere(ExploreSearch(cityId: c.id, cityName: c.name, text: text));
  }

  void _clear() => setState(() {
        _where = null;
        _date = null;
        _weekend = false;
        _guests = 1;
        _who = null;
        _text.clear();
        _step = _Step.where;
      });

  Future<void> _search() async {
    final ExploreSearch where;
    // Words still in the box count, even if no suggestion was tapped.
    final typed = _text.text.trim();
    if (_where case final w? when typed.isEmpty) {
      where = w;
    } else {
      final c = await ref.read(currentCityProvider.future);
      final wholeCity = typed.isEmpty || typed.toLowerCase() == c.name.toLowerCase();
      where = ExploreSearch(cityId: c.id, cityName: c.name, text: wholeCity ? null : typed);
    }
    if (!mounted) return;
    final s = ExploreSearch(
      cityId: where.cityId,
      cityName: where.cityName,
      areaId: where.areaId,
      areaName: where.areaName,
      text: where.text,
      nearby: where.nearby,
      date: _weekend ? null : _date,
      weekend: _weekend,
      guests: _guests,
    );
    ref.read(recentSearchesProvider.notifier).remember(s);
    if (widget.onDone case final done?) return done(s);
    context.pushReplacement(Routes.searchResults(s.toParams()));
  }

  String get _whenValue {
    if (_weekend) return 'This weekend';
    final d = _date;
    if (d == null) return 'Add dates';
    if (d == _today) return 'Today';
    if (d == _today.add(const Duration(days: 1))) return 'Tomorrow';
    return d.dayMonth;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: TopBar(
        title: 'Search',
        showBack: false,
        actions: <Widget>[
          AppIconButton(
            icon: Icons.close_rounded,
            label: 'Close',
            filled: true,
            onPressed: () => context.canPop() ? context.pop() : context.go(Routes.explore),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
              children: <Widget>[
                ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _Panel(
                        open: _step == _Step.where,
                        label: 'What or where',
                        value: _text.text.trim().isNotEmpty ? '“${_text.text.trim()}”' : (_where?.whereLabel ?? 'Anywhere'),
                        onOpen: () => setState(() => _step = _Step.where),
                        child: _WherePanel(
                          text: _text,
                          locating: _locating,
                          onPick: _pickWhere,
                          onText: _pickText,
                          onNearby: _nearby,
                          onType: () => setState(() {}),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _Panel(
                        open: _step == _Step.when,
                        label: 'When',
                        value: _whenValue,
                        onOpen: () => setState(() => _step = _Step.when),
                        child: _WhenPanel(
                          today: _today,
                          date: _date,
                          weekend: _weekend,
                          onChanged: (date, weekend) => setState(() {
                            _date = date;
                            _weekend = weekend;
                          }),
                          onNext: () => setState(() => _step = _Step.who),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _Panel(
                        open: _step == _Step.who,
                        label: 'Who',
                        value:
                            _who != null ? _WhoPanel.label(_who!) : (_guests <= 1 ? 'Add guests' : '$_guests guests'),
                        onOpen: () => setState(() => _step = _Step.who),
                        child: _WhoPanel(
                          guests: _guests,
                          who: _who,
                          onWho: (w) => setState(() {
                            _who = w;
                            _guests = _WhoPanel.guestsFor(w);
                          }),
                          onChanged: (g) => setState(() => _guests = g),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StickyBar(
            child: ContentWidth(
              child: Row(
                children: <Widget>[
                  AppButton.ghost(label: 'Clear all', expand: false, onPressed: _clear),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: 'Search',
                      icon: Icons.search_rounded,
                      variant: AppButtonVariant.sun,
                      onPressed: _search,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A step: a row with its answer when closed, the [child] when open.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.open,
    required this.label,
    required this.value,
    required this.onOpen,
    required this.child,
  });

  final bool open;
  final String label;
  final String value;
  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final card = AppCard(
      pop: open,
      padding: EdgeInsets.all(open ? AppSpacing.xl : AppSpacing.lg),
      onTap: open ? null : onOpen,
      semanticLabel: open ? null : '$label: $value',
      child: open
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(header: true, child: Text('$label?', style: AppText.h1.copyWith(fontSize: 28))),
                const SizedBox(height: AppSpacing.md),
                child,
              ],
            )
          : Row(
              children: <Widget>[
                Text(label, style: AppText.cardTitle.copyWith(color: AppColors.muted, fontWeight: FontWeight.w700)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    value,
                    style: AppText.cardTitle,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return AnimatedSize(
      duration: AppDurations.state,
      curve: AppDurations.enter,
      alignment: Alignment.topCenter,
      child: card,
    );
  }
}

class _WherePanel extends ConsumerWidget {
  const _WherePanel({
    required this.text,
    required this.locating,
    required this.onPick,
    required this.onText,
    required this.onNearby,
    required this.onType,
  });

  final TextEditingController text;
  final bool locating;
  final ValueChanged<ExploreSearch> onPick;

  /// Searches for an activity, type or host by name.
  final ValueChanged<String> onText;
  final ValueChanged<City> onNearby;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(currentCityProvider).value;
    final cities = ref.watch(citiesProvider).value ?? const <City>[];
    final hoods = city == null
        ? const <Neighbourhood>[]
        : ref.watch(neighbourhoodsProvider(city.id)).value ?? const <Neighbourhood>[];
    final recent = ref.watch(recentSearchesProvider);
    final typed = text.text.trim().toLowerCase();

    ExploreSearch inCity(City c) => ExploreSearch(cityId: c.id, cityName: c.name);
    ExploreSearch inHood(Neighbourhood n) => ExploreSearch(
          cityId: n.cityId,
          cityName: city?.name ?? '',
          areaId: n.id,
          areaName: n.name,
        );

    final places = <Widget>[
      for (final c in cities)
        if (typed.isEmpty || c.name.toLowerCase().contains(typed))
          _PlaceRow(
            icon: Icons.location_city_rounded,
            tint: AppColors.sunLight,
            title: c.name,
            subtitle: c.isLive ? 'City in ${c.state}' : '${c.state} · coming soon',
            onTap: c.isLive ? () => onPick(inCity(c)) : null,
          ),
      for (final n in hoods)
        if (typed.isEmpty || n.name.toLowerCase().contains(typed))
          _PlaceRow(
            icon: Icons.place_rounded,
            tint: AppColors.violetLight,
            title: n.name,
            subtitle: 'Neighbourhood in ${city?.name ?? ''}',
            onTap: () => onPick(inHood(n)),
          ),
    ];

    // From the second letter on, so one letter doesn't match everything.
    final found = city == null || typed.length < 2
        ? const AsyncData<List<ExperienceCardVm>>(<ExperienceCardVm>[])
        : ref.watch(searchResultsProvider(ExperienceQuery(cityId: city.id, text: typed)));
    final cards = found.value ?? const <ExperienceCardVm>[];
    final types = typed.length < 2
        ? const <ExperienceCategory>[]
        : <ExperienceCategory>[
            for (final c in ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[])
              if (c.name.toLowerCase().contains(typed)) c,
          ];
    // The mystery's host stays a surprise.
    final hosts = <String>{
      for (final c in cards)
        if (!c.experience.isMystery && c.hostName.toLowerCase().contains(typed)) c.hostName,
    };
    final activities = <Widget>[
      if (cards.isNotEmpty)
        _PlaceRow(
          icon: Icons.search_rounded,
          tint: AppColors.skyLight,
          title: '“${text.text.trim()}”',
          subtitle: 'See ${cards.length == 1 ? 'the 1 match' : 'all ${cards.length} matches'} in ${city!.name}',
          onTap: () => onText(text.text.trim()),
        ),
      for (final c in cards.take(4))
        _PlaceRow(
          icon: Icons.local_activity_outlined,
          tint: AppColors.sunLight,
          title: c.experience.title,
          subtitle: c.experience.isMystery ? c.category.name : '${c.category.name} · hosted by ${c.hostName}',
          onTap: () => context.push(Routes.experience(c.experience.slug)),
        ),
    ];
    final kinds = <Widget>[
      for (final c in types)
        _PlaceRow(
          icon: Icons.category_rounded,
          tint: AppColors.greenLight,
          title: c.name,
          subtitle: 'Type of activity',
          onTap: () => onText(c.name),
        ),
      for (final h in hosts.take(3))
        _PlaceRow(
          icon: Icons.person_rounded,
          tint: AppColors.violetLight,
          title: h,
          subtitle: 'Host',
          onTap: () => onText(h),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SearchField(
          controller: text,
          hint: 'Activity, host or place',
          onChanged: (_) => onType(),
          onSubmitted: (v) => v.trim().isEmpty ? null : onText(v.trim()),
          trailing: text.text.isEmpty
              ? null
              : AppIconButton(
                  icon: Icons.close_rounded,
                  label: 'Clear',
                  onPressed: () {
                    text.clear();
                    onType();
                  },
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (typed.isEmpty) ...<Widget>[
          if (city != null)
            _PlaceRow(
              icon: Icons.near_me_rounded,
              tint: AppColors.skyLight,
              iconColor: AppColors.royal,
              title: 'Nearby',
              subtitle: locating ? 'Finding you…' : 'Find what’s around you',
              onTap: locating ? null : () => onNearby(city),
            ),
          if (recent.isNotEmpty) ...<Widget>[
            const _Label('Recent searches'),
            for (final s in recent.take(3))
              _PlaceRow(
                icon: s.nearby ? Icons.near_me_rounded : Icons.history_rounded,
                tint: AppColors.bg,
                title: s.whereLabel,
                subtitle: s.date == null && !s.weekend ? (s.areaName == null && s.text == null ? null : s.cityName) : s.dateLabel,
                onTap: () => onPick(s),
              ),
          ],
          const _Label('Suggested destinations'),
        ],
        if (activities.isNotEmpty) ...<Widget>[const _Label('Activities'), ...activities],
        if (kinds.isNotEmpty) ...<Widget>[const _Label('Types and hosts'), ...kinds],
        if (typed.isNotEmpty && places.isNotEmpty) const _Label('Places'),
        if (places.isEmpty && activities.isEmpty && kinds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              found.isLoading
                  ? 'Searching…'
                  : 'Nothing matches “${text.text.trim()}”. Try an activity, a host or a neighbourhood.',
              style: AppText.bodyMuted,
            ),
          )
        else
          ...places.take(typed.isEmpty ? 8 : 20),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
        child: Semantics(header: true, child: Text(text.toUpperCase(), style: AppText.overline.copyWith(color: AppColors.muted))),
      );
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.icon,
    required this.tint,
    required this.title,
    this.subtitle,
    this.onTap,
    this.iconColor = AppColors.ink,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.mdR,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Opacity(
            opacity: onTap == null ? 0.5 : 1,
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: tint, borderRadius: AppRadii.mdR),
                  child: AppIcon(icon, color: iconColor, size: AppSizes.iconLg),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle case final s?) Text(s, style: AppText.smallMuted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WhenPanel extends StatelessWidget {
  const _WhenPanel({
    required this.today,
    required this.date,
    required this.weekend,
    required this.onChanged,
    required this.onNext,
  });

  final DateTime today;
  final DateTime? date;
  final bool weekend;
  final void Function(DateTime? date, bool weekend) onChanged;
  final VoidCallback onNext;

  Future<void> _pick(BuildContext context) async {
    final local = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      firstDate: local,
      lastDate: local.add(const Duration(days: 90)),
      initialDate: date == null ? local : DateTime(date!.year, date!.month, date!.day),
      helpText: 'Pick a day',
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day), false);
      onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tomorrow = today.add(const Duration(days: 1));
    final picked = date != null && date != today && date != tomorrow && !weekend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            AppChip(label: 'Any date', selected: date == null && !weekend, onTap: () => onChanged(null, false)),
            AppChip(
              label: 'Today',
              selected: date == today && !weekend,
              onTap: () {
                onChanged(today, false);
                onNext();
              },
            ),
            AppChip(
              label: 'Tomorrow',
              selected: date == tomorrow && !weekend,
              onTap: () {
                onChanged(tomorrow, false);
                onNext();
              },
            ),
            AppChip(
              label: 'This weekend',
              selected: weekend,
              onTap: () {
                onChanged(null, true);
                onNext();
              },
            ),
            AppChip(
              label: picked ? date!.dayMonth : 'Pick a date',
              icon: Icons.calendar_month_rounded,
              selected: picked,
              onTap: () => _pick(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _WhoPanel extends StatelessWidget {
  const _WhoPanel({required this.guests, required this.who, required this.onWho, required this.onChanged});

  final int guests;

  /// The same choices as Plan my day.
  final PlanWho? who;
  final ValueChanged<PlanWho> onWho;
  final ValueChanged<int> onChanged;

  static const int _most = 20;

  static const List<(PlanWho, String, IconData)> _options = <(PlanWho, String, IconData)>[
    (PlanWho.solo, 'Just me', Icons.person_rounded),
    (PlanWho.couple, 'Two of us', Icons.favorite_rounded),
    (PlanWho.friends, 'Friends', Icons.groups_rounded),
    (PlanWho.family, 'Family', Icons.family_restroom_rounded),
  ];

  static String label(PlanWho w) => _options.firstWhere((o) => o.$1 == w).$2;

  static int guestsFor(PlanWho w) => switch (w) {
        PlanWho.solo => 1,
        PlanWho.couple => 2,
        PlanWho.friends => 4,
        PlanWho.family => 4,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final (value, text, icon) in _options)
              AppChip(label: text, icon: icon, selected: who == value, onTap: () => onWho(value)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: <Widget>[
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Guests', style: AppText.bodyStrong),
                  Text('Everyone joining, you included', style: AppText.smallMuted),
                ],
              ),
            ),
            AppIconButton(
              icon: Icons.remove_rounded,
              label: 'One fewer guest',
              outlined: true,
              onPressed: guests > 1 ? () => onChanged(guests - 1) : null,
            ),
            SizedBox(
              width: 40,
              child: Text('$guests', style: AppText.h3, textAlign: TextAlign.center, semanticsLabel: '$guests guests'),
            ),
            AppIconButton(
              icon: Icons.add_rounded,
              label: 'One more guest',
              outlined: true,
              onPressed: guests < _most ? () => onChanged(guests + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}
