import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/rain_plan.dart';
import '../../domain/travel/stations.dart';
import '../../domain/travel/travel_time.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'customer_providers.dart';

/// The station travel times start from, or null until one is picked.
final travelFromProvider = Provider<Station?>((ref) => MumbaiTrains.byId(ref.watch(travelFromIdProvider).value));

/// How to get to a listing, in words. Null for cities without stations, and
/// for the mystery, whose place is secret.
String? travelLine(Experience e, City city, {Station? from, DateTime? startsAt, bool short = false}) {
  if (e.isMystery) return null;
  final near = TravelTime.nearest(city.slug, e.meetingLat, e.meetingLng);
  if (near == null) return null;
  if (from == null) {
    final (station, km) = near;
    return km <= TravelTime.nearStationKm ? 'Near ${station.name} station' : 'Nearest station: ${station.name}';
  }
  final t = TravelTime.estimate(from, e.meetingLat, e.meetingLng, arriveBy: startsAt);
  return 'About ${t.duration}${short ? '' : ' ${t.mode.label}'} from ${from.name}';
}

/// "~45 min" on cards, where the line is tight. Screen readers get "About".
String compactTravel(String line) => line.replaceFirst('About ', '~');

extension CardTravel on ExperienceCardVm {
  String? travelLineFrom(Station? from, {bool short = false}) => travelLine(experience, city, from: from, startsAt: nextSlot?.slot.startsAt, short: short);

  /// For cards, in the months it matters.
  String? rainLine(DateTime now) => switch (experience.rainPlan) {
    final p? when RainPlan.isSeason(now.ist) && !experience.isMystery => RainPlan.short(p),
    _ => null,
  };
}

/// Small icon and text: travel time or the rain plan.
class HintLine extends StatelessWidget {
  const HintLine(this.text, {super.key, required this.icon, this.color = AppColors.muted});

  const HintLine.travel(this.text, {super.key, this.color = AppColors.muted}) : icon = Icons.directions_transit_rounded;
  const HintLine.rain(this.text, {super.key, this.color = AppColors.muted}) : icon = Icons.umbrella_rounded;

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(icon, size: AppSizes.iconSm, color: color),
      ),
      const SizedBox(width: AppSpacing.xs),
      Expanded(
        child: Text(text, style: AppText.small.copyWith(color: color)),
      ),
    ],
  );
}

/// "Travelling from Andheri · Change". Nothing in cities without stations.
class TravelFromRow extends ConsumerWidget {
  const TravelFromRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(currentCityProvider).value;
    if (city == null || MumbaiTrains.of(city.slug).isEmpty || ref.watch(travelFromIdProvider).isLoading) return const SizedBox.shrink();
    final from = ref.watch(travelFromProvider);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => showStationPicker(context, ref),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Row(
            children: <Widget>[
              const Icon(Icons.directions_transit_rounded, size: AppSizes.iconMd, color: AppColors.ink),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(from == null ? 'See travel times from your station' : 'Estimated times from ${from.name}', style: AppText.small)),
              const SizedBox(width: AppSpacing.sm),
              Text(from == null ? 'Choose' : 'Change', style: AppText.link),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showStationPicker(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(cityRepositoryProvider);
  final current = ref.read(travelFromProvider);
  final stations = <Station>[...MumbaiTrains.stations]..sort((a, b) => a.name.compareTo(b.name));
  final picked = await BottomSheetX.show<String>(
    context,
    title: 'Where do you travel from?',
    fullHeight: true,
    overNav: true,
    builder: (_) => _StationPicker(stations: stations, current: current),
  );
  if (picked != null) await repo.setTravelFrom(picked.isEmpty ? null : picked);
}

class _StationPicker extends StatefulWidget {
  const _StationPicker({required this.stations, required this.current});

  final List<Station> stations;
  final Station? current;

  @override
  State<_StationPicker> createState() => _StationPickerState();
}

class _StationPickerState extends State<_StationPicker> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final found = widget.stations.where((s) => s.name.toLowerCase().contains(_text.trim().toLowerCase())).toList();
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          child: SearchField(hint: 'Search stations', onChanged: (v) => setState(() => _text = v)),
        ),
        const Padding(
          padding: AppSpacing.pageInsets,
          child: Text('Travel times are estimates, not live timings. We don’t need your location for them.', style: AppText.smallMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: found.isEmpty
              ? const EmptyState(compact: true, icon: Icons.search_off_rounded, title: 'No station found', message: 'Try the nearest big station instead.')
              : ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
                  children: <Widget>[
                    if (widget.current != null && _text.isEmpty)
                      SettingsRow(title: 'Don’t show travel times', icon: Icons.close_rounded, onTap: () => Navigator.of(context).pop('')),
                    for (final s in found)
                      SettingsRow(
                        title: s.name,
                        icon: Icons.directions_transit_rounded,
                        trailing: s.id == widget.current?.id ? const Icon(Icons.check_circle_rounded, color: AppColors.green) : null,
                        onTap: () => Navigator.of(context).pop(s.id),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Now, for choosing what a card says.
DateTime watchNow(WidgetRef ref) => ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
