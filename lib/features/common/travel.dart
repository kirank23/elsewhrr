import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/rain_plan.dart';
import '../../domain/discovery/ranking.dart';
import '../../domain/travel/meeting_spot.dart';
import '../../domain/travel/stations.dart';
import '../../domain/travel/travel_time.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Distances from where the person is, and sorting by them. Off for now: the
/// app neither shows them nor asks for the location. Set to true to bring back
/// "Near me", "Nearest" and "Use my location".
final distancesEnabledProvider = Provider<bool>((_) => false);

/// Where the person is now. Null until they share it. After that it's fetched
/// each time the app opens, and again on refresh.
final sharedPositionProvider = NotifierProvider<SharedPosition, (double, double)?>(SharedPosition.new);

class SharedPosition extends Notifier<(double, double)?> {
  @override
  (double, double)? build() {
    if (!ref.watch(distancesEnabledProvider)) return null;
    ref.listen(usesLocationProvider, (_, on) => Future<void>.microtask(() => _follow(on.value ?? false)), fireImmediately: true);
    return null;
  }

  void _follow(bool on) {
    if (!ref.mounted) return;
    if (!on) {
      if (!_finding) state = null;
    } else if (state == null) {
      find().ignore();
    }
  }

  bool _finding = false;

  /// Asks the phone. Returns what went wrong, or null.
  Future<String?> find() async {
    if (_finding) return null;
    _finding = true;
    final r = await ref.read(locationRepositoryProvider).current();
    if (!ref.mounted) return null;
    final problem = r.fold((p) {
      state = (p.lat, p.lng);
      return null;
    }, (f) => f.message);
    if (problem == null && !(ref.read(usesLocationProvider).value ?? false)) await ref.read(cityRepositoryProvider).setUsesLocation(true);
    _finding = false;
    return problem;
  }

  /// A fresh position, only for people who share it.
  Future<void> refresh() async {
    if (state != null) await find();
  }

  Future<void> turnOff() => ref.read(cityRepositoryProvider).setUsesLocation(false);
}

/// Whether the app may show where this is on a map: not for the mystery, and
/// not for a new listing, which starts at the city centre until it's placed.
bool hasMeetingPosition(Experience e, City city) => !e.isMystery && isPlaced(e, city);

/// The host has set the exact spot.
bool isPlaced(Experience e, City city) => MeetingSpot.isSet(e.meetingLat, e.meetingLng, cityLat: city.lat, cityLng: city.lng);

(Station, double)? nearestStation(Experience e, City city) => hasMeetingPosition(e, city) ? TravelTime.nearest(city.slug, e.meetingLat, e.meetingLng) : null;

/// Beyond this, a travel time means nothing.
const double _farKm = 150;

String distanceText(double km) => km < 1 ? 'Under 1 km' : '${km.toStringAsFixed(km < 9.95 ? 1 : 0)} km';

/// How far a listing is from [from], where the person is now: "12 km away ·
/// ~45 min by train". Until they share it, the nearest station. Null for the
/// mystery, whose place is secret.
String? travelLine(Experience e, City city, {(double, double)? from, DateTime? startsAt, bool short = false}) {
  if (!hasMeetingPosition(e, city)) return null;
  final near = nearestStation(e, city);
  if (from == null) {
    return near == null ? null : (near.$2 <= TravelTime.nearStationKm ? 'Near ${near.$1.name} station' : 'Nearest station: ${near.$1.name}');
  }
  final km = DiscoveryRanking.kmBetween(from.$1, from.$2, e.meetingLat, e.meetingLng);
  final distance = '${distanceText(km)}${short ? '' : ' away'}';
  if (near == null || km > _farKm) return distance;
  final t = TravelTime.estimate(from, e.meetingLat, e.meetingLng, arriveBy: startsAt);
  return '$distance · ~${t.duration}${short ? '' : ' ${t.mode.label}'}';
}

/// "~" read aloud.
String spoken(String line) => line.replaceFirst('~', 'about ');

extension CardTravel on ExperienceCardVm {
  /// Cards only say how far away something is, once the person shares where
  /// they are. Stations are on the Experience screen.
  String? travelLineFrom((double, double)? from, {bool short = false}) =>
      from == null ? null : travelLine(experience, city, from: from, startsAt: nextSlot?.slot.startsAt, short: short);

  /// For cards, in the months it matters.
  String? rainLine(DateTime now) => switch (experience.rainPlan) {
    final p? when RainPlan.isSeason(now.ist) && !experience.isMystery => RainPlan.short(p),
    _ => null,
  };
}

/// Small icon and text: travel time or the rain plan.
class HintLine extends StatelessWidget {
  const HintLine(this.text, {super.key, required this.icon, this.color = AppColors.muted});

  const HintLine.travel(this.text, {super.key, this.color = AppColors.muted}) : icon = Icons.near_me_rounded;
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

/// Asks for the location on a tap, never by itself.
Future<void> shareLocation(BuildContext context, WidgetRef ref) async {
  final problem = await ref.read(sharedPositionProvider.notifier).find();
  if (problem != null && context.mounted) Toast.show(context, problem, kind: ToastKind.error);
}

/// "See how far each one is · Use my location", then a way to turn it off.
class LocationRow extends ConsumerWidget {
  const LocationRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(distancesEnabledProvider) ? ref.watch(usesLocationProvider).value : null;
    if (on == null) return const SizedBox.shrink();
    final found = ref.watch(sharedPositionProvider) != null;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => on ? ref.read(sharedPositionProvider.notifier).turnOff() : shareLocation(context, ref),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Row(
            children: <Widget>[
              const Icon(Icons.my_location_rounded, size: AppSizes.iconMd, color: AppColors.ink),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                // The link drops to its own line when the text is large.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    Text(!on ? 'See how far each one is' : (found ? 'Distances from where you are now' : 'Finding you'), style: AppText.small),
                    Text(on ? 'Turn off' : 'Use my location', style: AppText.link),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Now, for choosing what a card says.
DateTime watchNow(WidgetRef ref) => ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
