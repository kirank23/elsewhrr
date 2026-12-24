import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../app/sign_in.dart';
import '../../../core/money.dart';
import '../../../data/models/models.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../../common/account_providers.dart';
import '../../common/customer_providers.dart';
import '../../common/gamification_providers.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/city_map.dart';
import '../passport_providers.dart';
import 'area_list_view.dart';
import 'area_sheet.dart';
import 'city_map_view.dart';
import 'india_map_screen.dart';
import '../../common/travel.dart';
import 'map_spots.dart';

/// Passport tab: the city map with its sheet, then the squad, streak and
/// invite cards.
class PassportScreen extends ConsumerStatefulWidget {
  const PassportScreen({super.key, this.area});

  /// Area to open on, from a link.
  final String? area;

  @override
  ConsumerState<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends ConsumerState<PassportScreen> {
  final TextEditingController _search = TextEditingController();
  bool _list = false;
  bool _india = false;
  final GlobalKey _printKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _openLinked();
  }

  @override
  void didUpdateWidget(PassportScreen old) {
    super.didUpdateWidget(old);
    if (old.area != widget.area) _openLinked();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openLinked() {
    final id = widget.area;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(passportPickProvider.notifier).area(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final city = ref.watch(passportCityProvider);
    final map = ref.watch(cityMapProvider(city));
    final passport = ref.watch(cityPassportProvider(city));
    // One wait for both, so there is one placeholder and not two in a row.
    final both = switch (map) {
      AsyncValue<CityMap>(:final value?) => passport.whenData(
        (p) => (value, p),
      ),
      AsyncValue<CityMap>(:final error?, :final stackTrace) =>
        AsyncError<(CityMap, CityPassport)>(
          error,
          stackTrace ?? StackTrace.current,
        ),
      _ => const AsyncLoading<(CityMap, CityPassport)>(),
    };
    // Picking an area from anywhere brings the map back.
    ref.listen(passportPickProvider, (_, next) {
      if (next.areaId != null && (_list || _india)) {
        setState(() {
          _list = false;
          _india = false;
        });
      }
    });
    return AppScaffold(
      hasFloatingNav: true,
      body: AsyncView<(CityMap, CityPassport)>(
        value: both,
        onRetry: () => ref
          ..invalidate(cityMapProvider(city))
          ..invalidate(cityPassportProvider(city)),
        skeleton: const SkeletonList(count: 4),
        builder: (context, v) => LayoutBuilder(
          builder: (context, c) => _page(v.$1, v.$2, c.biggest),
        ),
      ),
    );
  }

  Widget _page(CityMap map, CityPassport passport, Size size) {
    final pick = ref.watch(passportPickProvider);
    final area = pick.areaId == null ? null : map.area(pick.areaId!)?.id;
    final goldSelected = area != null && passport.areas[area]?.isGold == true;
    final detail = area == null
        ? null
        : ref.watch(areaDetailProvider(area)).value;
    final india = _india && ref.watch(indiaViewProvider);
    final found = _found(map);
    final spots = _near ? ref.watch(mapSpotsProvider(map.cityId)).value ?? const <MapSpot>[] : const <MapSpot>[];
    final mapCard = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          key: _printKey,
          child: CityMapView(
            map: map,
            passport: passport,
            spots: _near ? spots : null,
            onSpot: _openSpot,
            you: _near ? ref.watch(sharedPositionProvider) : null,
            selectedArea: area,
            quests: detail?.quests ?? const <AreaQuest>[],
            selectedQuest: pick.questId,
            onArea: (id) => id == null
                ? ref.read(passportPickProvider.notifier).clear()
                : ref.read(passportPickProvider.notifier).area(id),
            onQuest: (q) => ref.read(passportPickProvider.notifier).quest(q),
          ),
        ),
        // Outside the boundary, so it isn't in the shared picture.
        Positioned(
          right: AppSpacing.sm,
          bottom: AppSpacing.xxl + AppSpacing.xs,
          child: _MapMode(near: _near, onChanged: (v) => setState(() => _near = v)),
        ),
        Positioned(
          left: AppSpacing.xs,
          bottom: AppSpacing.xs,
          child: MapIconButton(
            icon: Icons.ios_share_rounded,
            label: 'Share my print',
            onTap: _sharePrint,
          ),
        ),
      ],
    );
    final Widget sheet = _near
        ? NearbySpotList(spots: spots, onSpot: _openSpot)
        : AreaSheet(
            map: map,
            passport: passport,
            areaId: area,
            questId: pick.questId,
          );
    final top = <Widget>[
      _header(map, passport),
      if (!india) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        _searchRow(),
        if (found != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _results(found, passport),
        ],
        const SizedBox(height: AppSpacing.md),
        _Summary(passport),
      ],
    ];
    if (india) {
      return _scroll(<Widget>[
        ...top,
        const SizedBox(height: AppSpacing.lg),
        IndiaMapView(
          passport: passport,
          onMumbai: () => setState(() => _india = false),
        ),
      ]);
    }
    if (_list) {
      return _scroll(<Widget>[
        ...top,
        const SizedBox(height: AppSpacing.md),
        AreaListView(map: map, passport: passport),
        const SizedBox(height: AppSpacing.xl),
        const _More(),
      ]);
    }
    if (size.width >= Breakpoints.sidePanel) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Padding(
              // A short, wide screen lets the map run behind the floating nav's
              // row, which sits in the middle and would otherwise halve it.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.navClearance,
              ),
              child: mapCard,
            ),
          ),
          SizedBox(
            width: (size.width * 0.44).clamp(320.0, 420.0),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.navClearance,
              ),
              children: <Widget>[
                ...top,
                const SizedBox(height: AppSpacing.md),
                sheet,
                const SizedBox(height: AppSpacing.xl),
                const _More(),
              ],
            ),
          ),
        ],
      );
    }
    // The map takes what the header and the sheet leave of the first screen,
    // so it shrinks on a small phone instead of being covered.
    final first = size.height - AppSpacing.navClearance;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.navClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ConstrainedBox(
            // Near you: the map keeps its size and the list follows it.
            constraints: BoxConstraints(minHeight: first > 0 && !_near ? first : 0),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ...top,
                  const SizedBox(height: AppSpacing.md),
                  if (_near)
                    // As tall as it is with quests, the list below it.
                    SizedBox(height: _mapHeight ?? 250, child: mapCard)
                  else
                    Expanded(
                      child: Stack(
                        children: <Widget>[
                          SizedBox(
                            height: goldSelected ? 180 : 250,
                            width: double.infinity,
                          ),
                          Positioned.fill(
                            child: LayoutBuilder(
                              builder: (context, c) {
                                _mapHeight = c.maxHeight;
                                return mapCard;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  if (!_near) sheet,
                ],
              ),
            ),
          ),
          if (_near) sheet,
          const SizedBox(height: AppSpacing.xl),
          const _More(),
        ],
      ),
    );
  }

  /// Shows activities near the person on the map instead of quests.
  bool _near = false;

  /// The map's height with quests, kept for Near you.
  double? _mapHeight;

  void _openSpot(MapSpot s) => context.push(Routes.experience(s.slug));

  Widget _scroll(List<Widget> children) => ListView(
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
          children: children,
        ),
      ),
    ],
  );

  Future<void> _sharePrint() async {
    final context = _printKey.currentContext;
    if (context == null) return;
    final boundary = context.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: 1080 / boundary.size.width,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null || !mounted) return;
    final passport = ref
        .read(cityPassportProvider(ref.read(passportCityProvider)))
        .value;
    final percent = passport?.printedPercent ?? 0;
    final map = ref.read(cityMapProvider(ref.read(passportCityProvider))).value;
    await SharePlus.instance.share(
      ShareParams(
        text:
            'MY MUMBAI · $percent% PRINTED\n${<String>[?map?.attribution, ?map?.licenseUrl].join('\n')}',
        files: <XFile>[
          XFile.fromData(
            bytes.buffer.asUint8List(),
            mimeType: 'image/png',
            name: 'my-mumbai-print.png',
          ),
        ],
        fileNameOverrides: const <String>['my-mumbai-print.png'],
      ),
    );
  }

  Widget _header(CityMap map, CityPassport passport) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    children: <Widget>[
      Semantics(
        header: true,
        label: 'Passport',
        excludeSemantics: true,
        child: Transform.rotate(
          angle: AppTilt.radians(AppTilt.sticker),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.sun,
              borderRadius: AppRadii.stickerR,
              border: Border.all(width: AppSizes.outline),
              boxShadow: AppShadows.popSmall,
            ),
            child: const Text('Passport', style: AppText.h2),
          ),
        ),
      ),
      if (ref.watch(indiaViewProvider))
        SizedBox(
          width: 190,
          child: SegmentedTabs<bool>(
            selected: _india,
            onChanged: (v) => setState(() => _india = v),
            tabs: <(bool, String)>[(false, map.cityName), (true, 'India')],
          ),
        )
      else
        PopupMenuButton<String>(
          tooltip: 'Choose passport city',
          onSelected: (id) => ref.read(passportCityProvider.notifier).set(id),
          itemBuilder: (context) => [
            for (final city
                in (ref.watch(citiesProvider).value ?? const <City>[]).where(
                  (c) => c.isLive,
                ))
              PopupMenuItem<String>(value: city.slug, child: Text(city.name)),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const AppIcon(Icons.location_city_rounded, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.xs),
              Text(map.cityName, style: AppText.h3),
              const AppIcon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
    ],
  );

  Widget _searchRow() => Row(
    children: <Widget>[
      Expanded(
        child: SearchField(
          controller: _search,
          hint: 'Search an area, like Bandra',
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      AppIconButton(
        icon: _list ? Icons.map_rounded : Icons.format_list_bulleted_rounded,
        label: _list ? 'Map' : 'List',
        filled: true,
        onPressed: () => setState(() => _list = !_list),
      ),
    ],
  );

  /// Null while nothing is typed.
  List<MapArea>? _found(CityMap map) {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return null;
    return map.areas
        .where(
          (a) =>
              a.name.toLowerCase().contains(q) ||
              a.shortName.toLowerCase().contains(q),
        )
        .take(6)
        .toList();
  }

  Widget _results(List<MapArea> found, CityPassport passport) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: found.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Text('No area with that name.', style: AppText.smallMuted),
          )
        : Column(
            children: <Widget>[
              for (final a in found)
                AreaRow(
                  area: a,
                  progress: passport.areas[a.id],
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    _search.clear();
                    setState(() => _list = false);
                    ref.read(passportPickProvider.notifier).area(a.id);
                  },
                ),
            ],
          ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary(this.passport);

  final CityPassport passport;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: <Widget>[
      StatusPill(
        label: '${passport.printedPercent}% printed',
        color: AppColors.sun,
      ),
      StatusPill(label: '${passport.goldCount} gold', color: AppColors.sun),
      StatusPill(
        label: '${passport.inProgressCount} in progress',
        color: AppColors.sky,
      ),
      StatusPill(
        label: '${passport.areaCount} areas',
        color: AppColors.surface,
        textColor: AppColors.ink,
      ),
    ],
  );
}

/// Below the map: people and perks, or a way in for visitors.
class _More extends ConsumerWidget {
  const _More();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(passportProvider).value;
    final xp = gameOn(ref, LaterGame.xpLevels);
    final credits = vm == null
        ? null
        : ref.watch(creditSummaryProvider).value?.balancePaise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (ref.watch(passportProvider).hasValue && vm == null) ...<Widget>[
          AppCard(
            pop: true,
            color: AppColors.sunLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('Your passport is waiting', style: AppText.h3),
                const Text(
                  'Log in to do quests and collect stamps.',
                  style: AppText.smallMuted,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Log in',
                  onPressed: () =>
                      requireSignIn(context, ref, SignInReason.account),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (gameOn(ref, LaterGame.squads)) SquadCard(signedIn: vm != null),
        if (vm != null) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              if (xp)
                AppChip(
                  label:
                      'Level ${vm.level.current.id} · ${vm.level.current.name}',
                  icon: Icons.bolt_rounded,
                  onTap: () => context.push(Routes.levels),
                ),
              if (gameOn(ref, LaterGame.streaks))
                AppChip(
                  label: vm.streakMonths == 0 ? 'Start a streak' : '${vm.streakMonths}-month streak',
                  icon: Icons.local_fire_department_rounded,
                  onTap: () => context.push(Routes.levels),
                ),
              AppChip(
                label: credits == null
                    ? 'Credits'
                    : '${Money.format(credits)} credits',
                icon: Icons.savings_rounded,
                onTap: () => context.push(Routes.credits),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            color: AppColors.ink,
            shadow: false,
            onTap: () => context.push(Routes.invite),
            child: Row(
              children: <Widget>[
                const MovingIcon(
                  Icons.card_giftcard_rounded,
                  size: 32,
                  color: AppColors.sun,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Invite friends, get ${Money.format(vm.referralRewardPaise)}',
                        style: AppText.h3.copyWith(color: AppColors.onInk),
                      ),
                      Text(
                        'Your code: ${vm.referralCode}',
                        style: AppText.small.copyWith(
                          color: AppColors.mutedOnInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const AppIcon(Icons.chevron_right_rounded, color: AppColors.onInk),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The squad, with a moving picture in the Welcome style.
class SquadCard extends ConsumerWidget {
  const SquadCard({super.key, required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = signedIn ? ref.watch(squadProvider).value : null;
    final title = v?.squad.name ?? 'Your squad';
    final line = v == null
        ? 'Explore with friends and reach goals together.'
        : v.tripsDone >= v.tripsTarget
        ? 'Goal reached! Where to next?'
        : '${v.tripsDone} of ${v.tripsTarget} trips together';
    return AppCard(
      pop: true,
      onTap: () => context.push(Routes.squad),
      semanticLabel: 'Squad. $title. $line',
      child: Row(
        children: <Widget>[
          Container(
            width: 100,
            height: 110,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(borderRadius: AppRadii.mdR),
            foregroundDecoration: BoxDecoration(
              borderRadius: AppRadii.mdR,
              border: Border.all(width: AppSizes.outline),
            ),
            child: WelcomeSceneLoop(
              builder: (_, picture) => picture(WelcomeScene.squad),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('SQUAD', style: AppText.overline),
                Text(title, style: AppText.h3),
                Text(line, style: AppText.smallMuted),
                if (v != null && v.members.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  AvatarStack(
                    names: <String>[for (final m in v.members) m.fullName],
                    urls: <String?>[for (final m in v.members) m.avatarUrl],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Quests or activities near you, on the map's corner.
class _MapMode extends StatelessWidget {
  const _MapMode({required this.near, required this.onChanged});

  final bool near;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget part(String label, bool value) {
      final on = near == value;
      return Semantics(
        button: true,
        selected: on,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AnimatedContainer(
              duration: AppDurations.tap,
              constraints: const BoxConstraints(minHeight: 36),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(color: on ? AppColors.ink : null, borderRadius: AppRadii.pillR),
              child: Text(
                label,
                textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3)),
                style: AppText.chip.copyWith(fontWeight: FontWeight.w800, color: on ? AppColors.surface : AppColors.ink),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.pillR,
        border: Border.all(width: AppSizes.outline),
        boxShadow: AppShadows.popSmall,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[part('Quests', false), part('Near you', true)]),
    );
  }
}
