import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../data/enums/enums.dart';
import '../../../data/mock/mock_database.dart';
import '../../../data/mock/repositories/mock_repo.dart';
import '../../../data/models/models.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/check_in.dart';
import '../domain/city_map.dart';
import 'mock_passport_engine.dart';
import 'passport_repository.dart';

/// Reads the city's map file, and progress from the mock database.
class MockPassportRepository extends MockRepo implements PassportRepository {
  MockPassportRepository(super.backend, super.fns);

  static final Map<String, CityMap> _maps = <String, CityMap>{};

  MockPassportEngine get _engine => fns.passport;

  Future<T> _run<T>(T Function() body) async => (await run<T>(body)).unwrap();

  @override
  Future<CityMap> cityMap(String cityId) async {
    final slug = db.cities.firstWhere((c) => c.id == cityId || c.slug == cityId)?.slug;
    if (slug == null) {
      throw const AppFailure.notFound('We don’t have a map for that city yet.');
    }
    var map = _maps[slug];
    if (map == null) {
      final raw = await rootBundle.load('assets/passport/${slug}_map.json');
      map = _maps[slug] = CityMap.fromJson(
        jsonDecode(utf8.decode(Uint8List.sublistView(raw))) as Map<String, dynamic>,
      );
    }
    final file = map;
    final added = db.areas.where((a) => a.cityId == _city(slug).id && a.lat != null && a.lng != null && file.area(a.slug) == null).toList();
    if (added.isEmpty) return file;
    // The same map again unless an added area changed, so the view keeps its place.
    final key = added.map((a) => '${a.slug}|${a.name}|${a.shortName}|${a.lat}|${a.lng}').join(';');
    if (_added?.$1 != key || _added?.$2 != file) {
      _added = (
        key,
        file,
        file.plus(<MapArea>[
          for (final a in added) MapArea.round(id: a.slug, name: a.name, shortName: a.shortName, at: file.projection.toMap(a.lat!, a.lng!)),
        ]),
      );
    }
    return _added!.$3;
  }

  /// The last map built with added areas: what they were, and the file's map.
  (String, CityMap, CityMap)? _added;

  City _city(String idOrSlug) {
    final c = db.cities.firstWhere((c) => c.id == idOrSlug || c.slug == idOrSlug);
    if (c == null) throw const AppFailure.notFound('We don’t have a map for that city yet.');
    return c;
  }

  @override
  Future<CityPassport> cityPassport(String cityId) => _run(() {
    final city = _city(cityId);
    final id = backend.meIdOrNull;
    final rows = db.areas.where((a) => a.cityId == city.id).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final areas = <String, AreaProgress>{for (final a in rows) a.slug: _engine.progress(id, a)};
    final recent = <(String, DateTime)>[
      for (final a in rows)
        if (areas[a.slug]!.inProgress) (a.slug, _engine.completions(id, a.id).map((c) => c.completedAt).reduce((x, y) => x.isAfter(y) ? x : y)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return CityPassport(cityId: cityId, areas: areas, recentAreaIds: <String>[for (final r in recent.take(3)) r.$1], rules: _engine.rules);
  });

  @override
  Future<AreaDetail> area(String areaId) => _run(() {
    final a = _engine.areaBySlug(areaId);
    final id = backend.meIdOrNull;
    final progress = _engine.progress(id, a);
    return AreaDetail(
      id: a.slug,
      name: a.name,
      regionLabel: a.regionLabel,
      description: a.description,
      progress: progress,
      quests: progress.isLive
          ? <AreaQuest>[
              for (final q in _engine.liveQuests(a.id, id)) _engine.quest(q, id),
            ]
          : const <AreaQuest>[],
    );
  });

  @override
  Future<CheckInResult> checkIn(CheckInRequest request) async => (await tx<CheckInResult>(() => _engine.checkIn(me, request))).unwrap();

  @override
  Future<List<AreaStamp>> stamps() => _run(() {
    final id = backend.meIdOrNull;
    final rows = db.userAreaStamps.where((s) => s.userId == id && s.tier == StampTier.gold && s.goldAt != null).toList()
      ..sort((a, b) => b.goldAt!.compareTo(a.goldAt!));
    return <AreaStamp>[
      for (final s in rows)
        if (db.areas.get(s.areaId) case final a?)
          AreaStamp(
            areaId: a.slug,
            areaName: a.shortName,
            cityName: db.cities.require(a.cityId).name,
            goldAt: s.goldAt!,
            rewardCode: _promo(s)?.code,
            rewardPaise: _promo(s)?.amountOffPaise ?? 0,
            rewardEndsAt: _promo(s)?.endsAt,
            seen: s.seenCelebration,
          ),
    ];
  });

  PromoCode? _promo(UserAreaStamp s) => s.rewardPromoId == null ? null : db.promoCodes.get(s.rewardPromoId!);

  @override
  Future<void> markCelebrated(String areaId) async {
    final id = backend.meIdOrNull;
    final s = db.userAreaStamps.get('$id|${_engine.areaBySlug(areaId).id}');
    if (s != null && !s.seenCelebration) db.userAreaStamps.put(s.copyWith(seenCelebration: true));
  }

  @override
  Future<Set<String>> reminders() => _run(
    () => <String>{
      for (final r in db.passportReminders.where((r) => r.userId == backend.meIdOrNull)) ...<String>[
        if (r.areaId != null) db.areas.require(r.areaId!).slug,
        ?r.questId,
      ],
    },
  );

  @override
  Future<void> remindAboutArea(String areaId) => _run(() {
    final id = _engine.areaBySlug(areaId).id;
    if (db.passportReminders.firstWhere((r) => r.userId == me && r.areaId == id) != null) return;
    db.passportReminders.put(PassportReminder(id: Ids.uuid(), userId: me, areaId: id, createdAt: now));
  });

  @override
  Future<void> remindAboutQuest(String questId) => _run(() {
    if (db.passportReminders.firstWhere((r) => r.userId == me && r.questId == questId) != null) return;
    db.passportReminders.put(PassportReminder(id: Ids.uuid(), userId: me, questId: questId, createdAt: now));
  });

  @override
  Future<String?> cityVote() => _run(() => db.cityVotes.get('${backend.meIdOrNull}')?.cityName);

  @override
  Future<void> voteForCity(String cityName) => _run(() => db.cityVotes.put(CityVote(userId: me, cityName: cityName, createdAt: now)));

  @override
  Stream<void> get changes => db.changesOf(const <String>{
    'session',
    'clock',
    Tables.areas,
    Tables.areaQuests,
    Tables.userAreaQuestCompletions,
    Tables.userAreaStamps,
    Tables.passportReminders,
    Tables.cityVotes,
  });
}
