import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:elsewhrr/core/result.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/features/passport/data/device_check_in.dart';
import 'package:elsewhrr/features/passport/data/mock_passport_repository.dart';
import 'package:elsewhrr/features/passport/domain/area_progress.dart';
import 'package:elsewhrr/features/passport/domain/area_quest.dart';
import 'package:elsewhrr/features/passport/domain/check_in.dart';
import 'package:elsewhrr/features/passport/domain/city_map.dart';
import 'package:elsewhrr/features/passport/domain/svg_path_parser.dart';
import 'package:elsewhrr/features/passport/ui/city_map_painter.dart';
import 'package:elsewhrr/features/passport/ui/tier_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../support/test_backend.dart';

Map<String, dynamic> asset(String name) =>
    jsonDecode(File('assets/passport/$name').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final map = CityMap.fromJson(asset('mumbai_map.json'));
  final mock = asset('mock_passport.json');
  final rules = PassportRules.fromJson(mock['rules'] as Map<String, dynamic>);
  final quests = (mock['quests'] as List<dynamic>).cast<Map<String, dynamic>>();

  group('path parser', () {
    test('one triangle', () {
      final p = parseSvgPath('M0 0L10 0L10 10Z');
      expect(p.computeMetrics().length, 1);
      expect(p.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      expect(p.contains(const Offset(8, 3)), isTrue);
      expect(p.contains(const Offset(2, 8)), isFalse);
    });
    test('two sub-paths make two contours', () {
      expect(
          parseSvgPath('M0 0L10 0L10 10ZM20 20L30 20L30 30Z')
              .computeMetrics()
              .length,
          2);
    });
    test('unknown commands don’t crash', () {
      for (final d in <String>[
        'M0 0C1 1 2 2 3 3L10 0L10 10Z',
        'hello',
        '',
        'M0',
        'M0 0L5 5Q1 1 2 2Z'
      ]) {
        expect(() => parseSvgPath(d), returnsNormally, reason: d);
      }
    });
  });

  group('map', () {
    test('every label hits its own area', () {
      expect(map.areas, hasLength(24));
      for (final a in map.areas) {
        expect(map.hitTest(a.label, slop: 12)?.id, a.id);
      }
    });
    test('water hits nothing', () {
      expect(map.hitTest(const Offset(20, 300), slop: 12), isNull);
      expect(map.hitTest(const Offset(-50, -50), slop: 12), isNull);
    });
    test('every quest location lands inside its own area', () {
      var n = 0;
      for (final q in quests) {
        final l = q['location'] as Map<String, dynamic>?;
        if (l == null) continue;
        n++;
        final at = map.projection
            .toMap((l['lat'] as num).toDouble(), (l['lng'] as num).toDouble());
        expect(map.area(q['area_id'] as String)!.path.contains(at), isTrue,
            reason: '${q['id']}');
      }
      expect(n, greaterThan(150));
    });
    test('zooming to any area keeps all of it in the card', () {
      for (final card in const <Size>[
        Size(320, 250),
        Size(320, 330),
        Size(400, 600)
      ]) {
        final camera = MapCamera(viewport: card, map: map.size);
        for (final a in map.areas) {
          final f = camera.focus(a.bounds);
          expect(f.zoom, inInclusiveRange(1, 3.2));
          final tl = camera.toScene(a.bounds.topLeft) * f.zoom + f.shift;
          final br = camera.toScene(a.bounds.bottomRight) * f.zoom + f.shift;
          expect(
              (Offset.zero & card).inflate(0.01).contains(tl) &&
                  (Offset.zero & card).inflate(0.01).contains(br),
              isTrue,
              reason: '${a.id} in $card');
        }
      }
    });
    test('close pins merge, and come apart when zoomed in', () {
      List<(String, Offset)> at(double zoom) => <(String, Offset)>[
            ('a', Offset.zero),
            ('b', Offset(20 * zoom, 0)),
            ('c', Offset(200 * zoom, 0))
          ];
      expect(PinCluster.group(at(1)).map((c) => c.items.length), <int>[2, 1]);
      expect(PinCluster.group(at(2)), hasLength(3));
    });
  });

  group('tiers', () {
    test('thresholds come from the rules', () {
      expect(<int>[0, 1, 2, 3, 9, 10, 12].map(rules.tierFor), <Tier>[
        Tier.none,
        Tier.bronze,
        Tier.bronze,
        Tier.silver,
        Tier.silver,
        Tier.gold,
        Tier.gold,
      ]);
      const other = PassportRules(
          bronzeAt: 1,
          silverAt: 2,
          goldAt: 4,
          minNonSeasonal: 4,
          rewardPaise: 0,
          rewardDays: 1);
      expect(other.tierFor(4), Tier.gold);
    });

    test('every area needs ten for gold, however few quests it has', () async {
      final (b, _, _) = await testBackend();
      await signIn(b, SeedIds.rohan);
      final passport = MockFunctions(b).passport;
      for (final a in b.db.areas.all) {
        final p = passport.progress(SeedIds.rohan, a);
        expect((p.rules.bronzeAt, p.rules.silverAt, p.rules.goldAt), (1, 3, 10), reason: a.slug);
      }
      final dadar = b.db.areas.firstWhere((a) => a.slug == 'dadar')!;
      final p = passport.progress(SeedIds.rohan, dadar);
      expect(passport.liveQuests(dadar.id), hasLength(1));
      expect((p.completed, p.tier, p.toNext), (1, Tier.bronze, 2));
    });

    group('motion map visuals', () {
      test('halftone radius follows quest progress and gold has no dots', () {
        AreaProgress progress(int completed, Tier tier) => AreaProgress(
              areaId: 'a',
              status: AreaStatus.live,
              completed: completed,
              tier: tier,
              rules: rules,
            );

        expect(halftoneRadius(progress(0, Tier.none)), 0);
        expect(halftoneRadius(progress(1, Tier.none)), closeTo(0.8, 0.001));
        expect(halftoneRadius(progress(9, Tier.silver)), closeTo(2.6, 0.001));
        expect(halftoneRadius(progress(10, Tier.gold)), 0);
      });

      test('printed percentage excludes coming-soon areas', () {
        final passport = CityPassport(
          cityId: 'mumbai',
          recentAreaIds: const <String>[],
          rules: rules,
          areas: <String, AreaProgress>{
            'live-a': AreaProgress(
                areaId: 'live-a',
                status: AreaStatus.live,
                completed: 5,
                tier: Tier.silver,
                rules: rules),
            'live-b': AreaProgress(
                areaId: 'live-b',
                status: AreaStatus.live,
                completed: 0,
                tier: Tier.none,
                rules: rules),
            'soon': AreaProgress(
                areaId: 'soon',
                status: AreaStatus.comingSoon,
                completed: 10,
                tier: Tier.gold,
                rules: rules),
          },
        );
        expect(passport.printedPercent, 25);
      });
    });
    test('an area needs one quest that isn’t seasonal', () {
      List<AreaQuest> list(int yearRound, int seasonal) => <AreaQuest>[
            for (int i = 0; i < yearRound + seasonal; i++)
              AreaQuest(
                  id: '$i',
                  areaId: 'x',
                  sort: i,
                  title: '',
                  meta: '',
                  kind: i < yearRound ? QuestKind.booked : QuestKind.seasonal),
          ];
      expect(rules.canGoLive(list(0, 5)), isFalse);
      expect(rules.canGoLive(list(1, 0)), isTrue);
    });
  });

  group('check-in rules', () {
    const spot = QuestPlace(lat: 19.0860, lng: 72.9081);
    const quest = AreaQuest(
        id: 'q',
        areaId: 'ghatkopar',
        sort: 1,
        title: 'Dosa',
        meta: '',
        kind: QuestKind.selfGuided,
        place: spot);
    final now = DateTime.utc(2026, 1, 10);
    CheckInResult at(
            {double lat = 19.0860,
            double accuracy = 10,
            bool mocked = false,
            AreaQuest q = quest}) =>
        CheckInRules.evaluate(
            q,
            CheckInRequest(
                questId: 'q',
                lat: lat,
                lng: 72.9081,
                accuracyM: accuracy,
                isMocked: mocked),
            now);
    test('accepts within the radius', () {
      expect(at().outcome, CheckInOutcome.ok);
      expect(at(lat: 19.0872).outcome, CheckInOutcome.ok,
          reason: 'about 130 m');
    });
    test('rejects too far, unclear and faked locations', () {
      final far = at(lat: 19.0968);
      expect(far.outcome, CheckInOutcome.tooFar);
      expect(far.distanceM, closeTo(1200, 10));
      expect(at(accuracy: 101).outcome, CheckInOutcome.lowAccuracy);
      expect(at(accuracy: double.nan).outcome, CheckInOutcome.lowAccuracy);
      expect(at(mocked: true).outcome, CheckInOutcome.mocked);
    });
    test('seasonal quests only in their months', () {
      const summer = AreaQuest(
          id: 's',
          areaId: 'x',
          sort: 1,
          title: '',
          meta: '',
          kind: QuestKind.seasonal,
          place: spot,
          season: QuestSeason(<int>[6, 7]));
      expect(at(q: summer).outcome, CheckInOutcome.outOfSeason);
    });
  });

  test('a photo is made smaller and loses its location data', () {
    final big = img.Image(width: 2400, height: 1200);
    big.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(19, 1);
    big.exif.imageIfd['Make'] = 'Phone';
    final raw = img.encodeJpg(big);
    expect(img.decodeJpg(raw)!.exif.isEmpty, isFalse,
        reason: 'the test photo has data to remove');
    final clean = img.decodeJpg(cleanPhoto(raw)!)!;
    expect((clean.width, clean.height), (1600, 800));
    expect(clean.exif.isEmpty, isTrue);
    expect(cleanPhoto(Uint8List.fromList(<int>[1, 2, 3])), isNull);
  });

  group('engine', () {
    late MockBackend b;
    late MockFunctions fns;
    late MockPassportRepository repo;
    setUp(() async {
      (b, fns, _) = await testBackend();
      await signIn(b, SeedIds.rohan);
      repo = MockPassportRepository(b, fns);
    });

    CheckInRequest here(AreaQuest q) => CheckInRequest(
        questId: q.id,
        lat: q.place!.lat,
        lng: q.place!.lng,
        accuracyM: 10,
        isMocked: false);

    test('the seed matches the mock file', () async {
      final p = await repo.cityPassport('mumbai');
      expect((p.goldCount, p.inProgressCount, p.areaCount), (2, 4, 24));
      expect(p.areas['ghatkopar']!.completed, 4);
      expect(p.areas['ghatkopar']!.tier, Tier.silver);
      expect(p.recentAreaIds, isNotEmpty);
      final d = await repo.area('ghatkopar');
      expect(d.quests, hasLength(12));
      expect(d.quests.where((q) => q.place != null), hasLength(11));
    });

    test('a check-in counts once and earns the next stamp', () async {
      var d = await repo.area('ghatkopar');
      final open = d.quests
          .where((q) => q.kind == QuestKind.selfGuided && !q.done)
          .toList();
      expect(open, hasLength(2));
      var r = await repo.checkIn(here(open[0]));
      expect((r.outcome, r.completed, r.tierUp), (CheckInOutcome.ok, 5, false));
      expect((await repo.checkIn(here(open[0]))).outcome,
          CheckInOutcome.alreadyDone);
      r = await repo.checkIn(here(open[1]));
      expect((r.completed, r.tier, r.tierUp), (6, Tier.silver, false));
      d = await repo.area('ghatkopar');
      expect(checkInMessage(open[1], r, d.name, rules),
          'Quest done · 6 of 10 in Ghatkopar');
    });

    test('the app can’t check in to a booked quest', () async {
      final booked = (await repo.area('ghatkopar'))
          .quests
          .firstWhere((q) => q.kind == QuestKind.booked && !q.done);
      await expectLater(repo.checkIn(here(booked)), throwsA(isA<AppFailure>()));
    });

    test(
        'gold gives one ₹200 code for 60 days that only its owner can use, and stays gold',
        () async {
      final area = b.db.areas.firstWhere((a) => a.slug == 'ghatkopar')!;
      final codes = b.db.promoCodes.all.length;
      for (final q
          in b.db.areaQuests.where((q) => q.areaId == area.id).toList()) {
        fns.passport.complete(SeedIds.rohan, q, QuestCompletionSource.booking);
      }
      final stamp =
          (await repo.stamps()).firstWhere((s) => s.areaId == 'ghatkopar');
      expect(stamp.seen, isFalse);
      expect(stamp.rewardPaise, 20000);
      expect(stamp.rewardEndsAt!.difference(b.now).inDays,
          inInclusiveRange(59, 61));
      expect(b.db.promoCodes.all.length, codes + 1,
          reason: 'one reward, not one per later quest');
      final promo =
          b.db.promoCodes.firstWhere((p) => p.code == stamp.rewardCode)!;
      expect(b.canUsePromo(promo, SeedIds.rohan), isTrue);
      expect(b.canUsePromo(promo, SeedIds.priya), isFalse);

      for (final q in b.db.areaQuests
          .where((q) => q.areaId == area.id)
          .take(5)
          .toList()) {
        b.db.areaQuests.put(q.copyWith(isLive: false));
      }
      final after = (await repo.cityPassport('mumbai')).areas['ghatkopar']!;
      expect(after.tier, Tier.gold);
      expect(after.isLive, isTrue,
          reason: 'a finished area doesn’t go back to coming soon');

      await repo.markCelebrated('ghatkopar');
      expect((await repo.stamps()).every((s) => s.seen), isTrue);
    });

    test('an area with nothing to do all year is coming soon', () async {
      final area = b.db.areas.firstWhere((a) => a.slug == 'ghatkopar')!;
      for (final q in b.db.areaQuests
          .where((q) => q.areaId == area.id && q.seasonMonths == null)
          .toList()) {
        expect((await repo.cityPassport('mumbai')).areas['ghatkopar']!.status,
            AreaStatus.live);
        b.db.areaQuests.put(q.copyWith(isLive: false));
      }
      expect((await repo.cityPassport('mumbai')).areas['ghatkopar']!.status,
          AreaStatus.comingSoon);
    });

    test('next door is the nearest open area that isn’t gold', () async {
      final p = await repo.cityPassport('mumbai');
      final next = nextDoor(map, p, 'ghatkopar')!;
      expect(p.areas[next.id]!.isLive && !p.areas[next.id]!.isGold, isTrue);
      final from = map.area('ghatkopar')!.label;
      for (final a in map.areas.where((a) =>
          a.id != 'ghatkopar' &&
          p.areas[a.id]!.isLive &&
          !p.areas[a.id]!.isGold)) {
        expect((a.label - from).distance,
            greaterThanOrEqualTo((next.label - from).distance));
      }
    });

    test('visitors see the map with no progress', () async {
      await b.setSession(null);
      final p = await repo.cityPassport('mumbai');
      expect((p.goldCount, p.inProgressCount), (0, 0));
      expect(await repo.stamps(), isEmpty);
    });
  });
}
