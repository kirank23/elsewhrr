import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../data/models/models.dart';
import '../../../domain/discovery/ranking.dart';
import '../../../theme/theme.dart';
import '../../common/customer_providers.dart';
import '../../common/travel.dart';

/// An activity on the Passport map: a 3D emoji in a white bubble, its name,
/// and a line in italics, like a pin someone saved.
@immutable
class MapSpot {
  const MapSpot({
    required this.id,
    required this.slug,
    required this.lat,
    required this.lng,
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.km,
  });

  final String id;
  final String slug;
  final double lat;
  final double lng;
  final String title;

  /// "food walk · Fri · 7 am".
  final String subtitle;

  /// Asset path.
  final String emoji;

  /// From the person, once they share where they are.
  final double? km;

  /// What the activity is, as an emoji: words in the title first, then the
  /// category.
  static String emojiFor(Experience e, String categoryId) {
    final t = '${e.title} ${e.tags.join(' ')}'.toLowerCase();
    String? pick(Map<String, String> words) => words.entries.where((w) => t.contains(w.key)).map((w) => w.value).firstOrNull;
    final name = pick(const <String, String>{
          'art deco': 'classical_building',
          'heritage': 'classical_building',
          'fort': 'classical_building',
          'temple': 'hindu_temple',
          'mosque': 'mosque',
          'church': 'church',
          'pottery': 'artist_palette',
          'kayak': 'canoe',
          'sail': 'sailboat',
          'surf': 'water_wave',
          'rappel': 'mountain',
          'waterfall': 'droplet',
          'trek': 'hiking_boot',
          'camp': 'camping',
          'cycl': 'bicycle',
          'bike': 'bicycle',
          'beach': 'beach_with_umbrella',
          'koli': 'sailboat',
          'sunrise': 'sunset',
          'sunset': 'sunset',
          'stargaz': 'glowing_star',
          'chai': 'teacup_without_handle',
          'tea ': 'teacup_without_handle',
          'cook': 'cooking',
          'bak': 'bread',
          'sushi': 'sushi',
          'curry': 'curry_rice',
          'food': 'steaming_bowl',
          'cocktail': 'cocktail_glass',
          'wine': 'wine_glass',
          'comedy': 'performing_arts',
          'theatre': 'performing_arts',
          'karaoke': 'microphone',
          'music': 'guitar',
          'dance': 'woman_dancing',
          'yoga': 'person_in_lotus_position',
          'market': 'shopping_bags',
          'paint': 'paintbrush',
          'photo': 'camera_with_flash',
          'art': 'artist_palette',
          'walk': 'person_walking',
        }) ??
        switch (categoryId) {
          'walks' => 'person_walking',
          'treks' => 'hiking_boot',
          'food' => 'steaming_bowl',
          'workshops' => 'artist_palette',
          'camping' => 'camping',
          'water' => 'canoe',
          'nightlife' => 'cocktail_glass',
          'wellness' => 'person_in_lotus_position',
          'dance_fitness' => 'woman_dancing',
          _ => 'round_pushpin',
        };
    return 'assets/emoji/$name.png';
  }
}

/// Activities in the Passport city with a meeting spot on the map, nearest
/// first once the person shares where they are. Mystery listings stay off.
final mapSpotsProvider = FutureProvider.autoDispose.family<List<MapSpot>, String>((ref, citySlug) async {
  final cities = await ref.watch(citiesProvider.future);
  final city = cities.where((c) => c.slug == citySlug).firstOrNull;
  if (city == null) return const <MapSpot>[];
  final cards = await ref.watch(cityExperiencesProvider(city.id).future);
  final from = ref.watch(sharedPositionProvider);
  final now = ref.read(clockProvider).now();
  final spots = <MapSpot>[
    for (final c in cards)
      if (hasMeetingPosition(c.experience, city))
        MapSpot(
          id: c.experience.id,
          slug: c.experience.slug,
          lat: c.experience.meetingLat,
          lng: c.experience.meetingLng,
          title: c.experience.title,
          subtitle: <String>[
            c.category.name.toLowerCase(),
            if (c.nextSlot case final n? when n.seatsLeft > 0) n.slot.startsAt.nextOn(now),
          ].join(' · '),
          emoji: MapSpot.emojiFor(c.experience, c.category.id),
          km: from == null ? null : DiscoveryRanking.kmBetween(from.$1, from.$2, c.experience.meetingLat, c.experience.meetingLng),
        ),
  ];
  if (from != null) spots.sort((a, b) => a.km!.compareTo(b.km!));
  return spots;
});

/// The bubble, with the name beside it when there is room.
class SpotPin extends StatelessWidget {
  const SpotPin({super.key, required this.spot, required this.onTap, this.showLabel = true, this.selected = false});

  final MapSpot spot;
  final VoidCallback onTap;
  final bool showLabel;
  final bool selected;

  static const double bubble = 40;

  @override
  Widget build(BuildContext context) {
    final side = selected ? bubble * 1.4 : bubble;
    return Semantics(
      button: true,
      label: '${spot.title}, ${spot.subtitle}${spot.km == null ? '' : ', ${distanceText(spot.km!)} away'}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: AppDurations.tap,
              width: side,
              height: side,
              padding: EdgeInsets.all(side * 0.17),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: selected ? Border.all(color: AppColors.royal, width: 3) : null,
                boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x330E1726), blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: Image.asset(spot.emoji, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
            ),
            if (showLabel) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: labelWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(spot.title, style: _title, maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling),
                    Text(spot.subtitle, style: _subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static const double labelWidth = 120;

  static const List<Shadow> _halo = <Shadow>[
    Shadow(color: Colors.white, blurRadius: 3),
    Shadow(color: Colors.white, blurRadius: 6),
  ];
  static final TextStyle _title = AppText.caption.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 12, height: 1.15, shadows: _halo);
  static final TextStyle _subtitle = AppText.caption.copyWith(fontStyle: FontStyle.italic, color: AppColors.muted, fontSize: 11, height: 1.15, shadows: _halo);
}

/// Where the person is: a blue dot with a soft ring.
class YouDot extends StatelessWidget {
  const YouDot({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'You are here',
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.royal.withValues(alpha: 0.18), shape: BoxShape.circle),
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.royal,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
            ),
          ),
        ),
      );
}

/// Under the map in "Near you": the closest activities, and a way to share
/// where you are.
class NearbySpotList extends ConsumerWidget {
  const NearbySpotList({super.key, required this.spots, required this.onSpot, this.max = 6});

  final List<MapSpot> spots;
  final ValueChanged<MapSpot> onSpot;
  final int max;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shared = ref.watch(sharedPositionProvider) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(shared ? 'Closest to you' : 'Activities on the map', style: AppText.h3),
              ),
            ),
            if (!shared)
              TextButton.icon(
                onPressed: () async {
                  final problem = await ref.read(sharedPositionProvider.notifier).find();
                  if (problem != null && context.mounted) {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(problem)));
                  }
                },
                icon: const Icon(Icons.my_location_rounded, size: 18),
                label: const Text('Use my location'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (spots.isEmpty)
          const Text('No activities with a meeting spot here yet.', style: AppText.bodyMuted)
        else
          for (final s in spots.take(max))
            InkWell(
              borderRadius: AppRadii.mdR,
              onTap: () => onSpot(s),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[BoxShadow(color: AppColors.shadowStrong, blurRadius: 10, offset: Offset(0, 3))],
                      ),
                      child: Image.asset(s.emoji, excludeFromSemantics: true),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(s.title, style: AppText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(s.subtitle, style: AppText.smallMuted.copyWith(fontStyle: FontStyle.italic), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    if (s.km case final km?) ...<Widget>[
                      const SizedBox(width: AppSpacing.sm),
                      Text(distanceText(km), style: AppText.caption),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
