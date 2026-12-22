import 'dart:async';
import 'dart:convert';

import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/core/motion/motion.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/functions/mock_functions.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/models/models.dart';
import 'package:elsewhrr/features/passport/data/device_check_in.dart';
import 'package:elsewhrr/features/passport/data/map_license.dart';
import 'package:elsewhrr/features/passport/domain/area_quest.dart';
import 'package:elsewhrr/features/passport/passport_providers.dart';
import 'package:elsewhrr/features/passport/ui/area_list_view.dart';
import 'package:elsewhrr/features/passport/ui/area_quests_screen.dart';
import 'package:elsewhrr/features/passport/ui/area_sheet.dart';
import 'package:elsewhrr/features/passport/ui/check_in_flow.dart';
import 'package:elsewhrr/features/passport/ui/city_map_view.dart';
import 'package:elsewhrr/features/passport/ui/india_map_screen.dart';
import 'package:elsewhrr/features/passport/ui/map_spots.dart';
import 'package:elsewhrr/features/passport/ui/passport_screen.dart';
import 'package:elsewhrr/features/passport/ui/tier_up.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

/// Every Passport page, for the safe-area and size tests.
List<String> passportLocations(MockBackend b) => <String>[
  Routes.passport,
  Routes.passportAt('ghatkopar'),
  Routes.area('ghatkopar'),
  Routes.area('kurla'),
  Routes.goldStamp('colaba'),
  Routes.goldStamp('kurla'),
  Routes.stamps,
  Routes.levels,
  Routes.squad,
];

/// 1 × 1 PNG.
final Uint8List _pixel = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class _FakeDevice implements CheckInDevice {
  _FakeDevice(this.answer);

  (SpotReading?, LocateProblem?) Function(QuestPlace p) answer;
  int asked = 0;
  bool settings = false;

  static (SpotReading?, LocateProblem?) there(QuestPlace p) => ((lat: p.lat, lng: p.lng, accuracyM: 8.0, isMocked: false), null);

  @override
  Future<(SpotReading?, LocateProblem?)> locate(QuestPlace place) async {
    asked++;
    return answer(place);
  }

  @override
  Future<Uint8List?> takePhoto() async => _pixel;

  @override
  Future<String> savePhoto(String questId, Uint8List jpeg) async => 'file:///photo-$questId.jpg';

  @override
  Future<void> openSettings() async => settings = true;
}

void main() {
  final map = find.byType(CityMapView);
  final pins = find.descendant(of: map, matching: find.byWidgetPredicate((w) => w is QuestPin || w is QuestClusterPin));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.takeException(), isNull);
  }

  Future<AppHarness> open(WidgetTester tester, {Size size = const Size(360, 740), double textScale = 1, bool visitor = false}) async {
    final h = await AppHarness.pump(tester, userId: visitor ? null : SeedIds.rohan, size: size, textScale: textScale);
    await h.visit(Routes.passport);
    await settle(tester);
    return h;
  }

  ProviderContainer of(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(PassportScreen, skipOffstage: false)));
  ({String? areaId, String? questId}) picked(WidgetTester tester) => of(tester).read(passportPickProvider);
  Finder area(String name) => find.descendant(of: map, matching: find.bySemanticsLabel(RegExp('^$name, ')));

  Future<void> scrollTap(WidgetTester tester, Finder f) async {
    await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  int pinnedQuests(WidgetTester tester) {
    var n = 0;
    for (final w in tester.widgetList(pins)) {
      n += w is QuestClusterPin ? w.numbers.length : 1;
    }
    return n;
  }

  for (final size in const <Size>[Size(360, 740), Size(390, 844)]) {
    testWidgets('Tapping Ghatkopar selects it; pin 5; back; All Mumbai @ $size', (tester) async {
      await open(tester, size: size);
      expect(find.text('Tap an area · pinch to zoom'), findsOneWidget);
      expect(find.textContaining('DataMeet'), findsOneWidget);
      expect(pins, findsNothing);

      await tester.tapAt(tester.getCenter(area('Ghatkopar')));
      await settle(tester);
      expect(picked(tester).areaId, 'ghatkopar');
      expect(find.descendant(of: find.byType(AreaSheet), matching: find.text('Ghatkopar')), findsOneWidget);
      expect(find.descendant(of: find.byType(AreaSheet), matching: find.text('Bronze')), findsOneWidget);
      expect(pinnedQuests(tester), 11, reason: 'the friends quest has no single place');
      expect(find.text('Tap an area · pinch to zoom'), findsNothing);
      expect(find.textContaining('DataMeet'), findsOneWidget);

      final five = find.bySemanticsLabel(RegExp('^Quest 5: .*not done'));
      for (var i = 0; i < 4 && five.evaluate().isEmpty; i++) {
        await tester.tap(find.byWidgetPredicate((w) => w is QuestClusterPin && w.numbers.contains(5)));
        await settle(tester);
      }
      await tester.tap(five);
      await settle(tester);
      expect(find.textContaining('Farsan trail'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp('^Back to Ghatkopar')));
      await settle(tester);
      expect(find.text('See quests'), findsOneWidget);

      await tester.tap(find.text('All Mumbai'));
      await settle(tester);
      expect(picked(tester).areaId, isNull);
      expect(pins, findsNothing);
      expect(find.text('Tap an area · pinch to zoom'), findsOneWidget);
    });
  }

  testWidgets('Tapping water clears the choice', (tester) async {
    await open(tester);
    of(tester).read(passportPickProvider.notifier).area('colaba');
    await settle(tester);
    await tester.tapAt(tester.getBottomLeft(map) + const Offset(12, -60));
    await settle(tester);
    expect(picked(tester).areaId, isNull);
  });

  testWidgets('Search: "band" finds Bandra', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'band');
    await settle(tester);
    await tester.tap(find.byType(AreaRow).first);
    await settle(tester);
    expect(picked(tester).areaId, 'bandra');
    expect(find.byType(AreaRow), findsNothing);
  });

  testWidgets('Share my print sits on the map, outside the shared picture, and goes with the map', (tester) async {
    await open(tester);
    final share = find.byType(MapIconButton);
    expect(share, findsOneWidget);
    expect(find.bySemanticsLabel('Share my print'), findsOneWidget);
    expect(find.descendant(of: map, matching: share), findsNothing);
    final at = tester.getRect(share);
    final card = tester.getRect(map);
    expect(card.contains(at.topLeft) && card.contains(at.bottomRight), isTrue);
    expect(at.size.shortestSide, greaterThanOrEqualTo(44));
    expect(share.hitTestable(), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('List'));
    await settle(tester);
    expect(share, findsNothing);
  });

  testWidgets('The map credit opens its licence', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') opened.add((call.arguments as Map<Object?, Object?>)['url']);
      return true;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await open(tester);
    await tester.tap(find.textContaining('DataMeet'));
    await settle(tester);
    expect(opened, <String>['https://creativecommons.org/licenses/by-sa/2.5/in/']);
  });

  testWidgets('Settings opens the licences page, which lists the map', (tester) async {
    final h = await open(tester);
    await h.visit(Routes.accountSettings);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Open-source licences'), 200, scrollable: find.byType(Scrollable).first);
    await scrollTap(tester, find.text('Open-source licences'));
    expect(find.byType(LicensePage), findsOneWidget);

    registerMapLicense();
    final entry = await tester.runAsync(
      () => LicenseRegistry.licenses.firstWhere((l) => l.packages.contains('Mumbai ward boundaries (DataMeet)')),
    );
    expect(entry!.paragraphs.map((p) => p.text).join(' '), contains('creativecommons.org/licenses/by-sa/2.5/in/'));
  });

  testWidgets('Coming soon: Notify me, no pins. Gold: See stamp', (tester) async {
    final h = await open(tester);
    final soon = h.backend.db.areas.firstWhere((a) => !h.backend.areaIsOpen(a))!;
    of(tester).read(passportPickProvider.notifier).area(soon.slug);
    await settle(tester);
    expect(pins, findsNothing);
    await tester.tap(find.text('Notify me'));
    await settle(tester);
    expect(find.text('We’ll tell you'), findsOneWidget);
    expect(h.backend.db.passportReminders.where((r) => r.areaId == soon.id && r.userId == SeedIds.rohan), hasLength(1));

    // The message sits over the sheet for three seconds.
    await settle(tester);
    await settle(tester);
    of(tester).read(passportPickProvider.notifier).area('colaba');
    await settle(tester);
    await tester.tap(find.text('See stamp'));
    await settle(tester);
    expect(find.byType(GoldStampScreen), findsOneWidget);
  });

  testWidgets('List view: 24 labelled rows, open areas first; a row opens its quests', (tester) async {
    final h = await open(tester, size: const Size(360, 2600));
    await tester.tap(find.bySemanticsLabel('List'));
    await settle(tester);
    final rows = tester.widgetList<AreaRow>(find.byType(AreaRow)).toList();
    expect(rows, hasLength(24));
    final live = rows.map((r) => r.progress!.isLive).toList();
    expect(live.lastIndexOf(true), lessThan(live.indexOf(false)));
    for (final r in rows) {
      expect(find.bySemanticsLabel(areaSpoken(r.area.name, r.progress)), findsWidgets, reason: r.area.id);
    }
    expect(find.bySemanticsLabel('Ghatkopar, Bronze, 4 of 10 done'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ghatkopar, Bronze, 4 of 10 done'));
    await settle(tester);
    expect(h.router.state.uri.path, Routes.area('ghatkopar'));
  });

  testWidgets('Reduce motion: the camera jumps', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    double zoom() => tester.widget<InteractiveViewer>(find.byType(InteractiveViewer)).transformationController!.value.getMaxScaleOnAxis();
    expect(zoom(), 1);
    of(tester).read(passportPickProvider.notifier).area('ghatkopar');
    await tester.pump();
    await tester.pump();
    final at = zoom();
    expect(at, greaterThan(1.5));
    await settle(tester);
    expect(zoom(), closeTo(at, 0.6), reason: 'only the sheet’s new height can move it again');
  });

  testWidgets('Each kind of quest has its own button', (tester) async {
    final h = await open(tester, size: const Size(390, 1800));
    final db = h.backend.db;
    final ghatkopar = db.areas.firstWhere((a) => a.slug == 'ghatkopar')!;
    // One of the booked quests gets a listing, as the admin page allows.
    final walk = db.areaQuests.firstWhere((q) => q.areaId == ghatkopar.id && q.sortOrder == 7)!;
    db.areaQuests.put(walk.copyWith(experienceId: SeedIds.experience('koli-village-sunrise-walk')));
    await h.visit(Routes.area('ghatkopar'));
    await settle(tester);
    for (final (sort, button) in const <(int, String)>[
      (1, 'Done'),
      (5, 'Remind me'),
      (6, 'Coming soon'),
      (7, 'See times'),
      (10, 'Invite friends'),
      (11, 'Remind me'),
    ]) {
      await scrollTap(tester, find.bySemanticsLabel(RegExp('^Quest $sort: ')));
      expect(
        find.descendant(of: find.byType(BottomSheet), matching: find.text(button)),
        findsOneWidget,
        reason: 'quest $sort',
      );
      final sheet = tester.getRect(find.byType(BottomSheet));
      final b = tester.getRect(
        find.ancestor(
          of: find.descendant(of: find.byType(BottomSheet), matching: find.text(button)),
          matching: find.byType(AppButton),
        ),
      );
      expect(sheet.bottom - b.bottom, greaterThanOrEqualTo(24), reason: 'space below $button');
      expect(b.left - sheet.left, greaterThanOrEqualTo(20), reason: 'space beside $button');
      if (button == 'Done') expect(b.width, lessThan(sheet.width / 2));
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
    }
    await scrollTap(tester, find.text('Seasonal').first);
    expect(find.bySemanticsLabel(RegExp('^Quest 11: ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Quest 5: ')), findsNothing);
  });

  group('check-in', () {
    Future<(AppHarness, _FakeDevice)> start(WidgetTester tester, (SpotReading?, LocateProblem?) Function(QuestPlace) answer) async {
      final device = _FakeDevice(answer);
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1400), device: device);
      await h.visit(Routes.area('ghatkopar'));
      await settle(tester);
      // Self-guided quests say "Coming soon" until an activity is added
      // there, so the flow starts here as it will from that activity.
      final screen = tester.state<ConsumerState>(find.byType(AreaQuestsScreen));
      final quest = screen.ref.read(areaDetailProvider('ghatkopar')).value!.quests.firstWhere((q) => q.sort == 6);
      unawaited(startCheckIn(screen.context, screen.ref, quest));
      await settle(tester);
      expect(find.textContaining('We don’t keep your location'), findsOneWidget);
      expect(device.asked, 0, reason: 'explain first');
      await tester.tap(find.text('Continue'));
      await settle(tester);
      return (h, device);
    }

    int done(AppHarness h) => h.backend.db.userAreaQuestCompletions
        .where((c) => c.userId == SeedIds.rohan && c.source == QuestCompletionSource.checkIn && c.photoPath != null)
        .length;

    testWidgets('at the spot: photo, done, and the photo stays private without consent', (tester) async {
      final (h, _) = await start(tester, _FakeDevice.there);
      final before = done(h);
      await tester.tap(find.text('Show this photo on my public profile'));
      await settle(tester);
      expect(find.textContaining('agreed to it being shown'), findsOneWidget);
      await tester.tap(find.text('Use photo'));
      await settle(tester);
      expect(done(h), before + 1);
      final c = h.backend.db.userAreaQuestCompletions.where((c) => c.photoPath?.startsWith('file:///photo-') ?? false).single;
      expect((c.photoPublic, c.peopleConsent), (false, false));
      expect(find.textContaining('5 of 10 in Ghatkopar'), findsOneWidget);
      expect(find.text('5 of 10 quests'), findsOneWidget);
      // Back on the area, the quest's sheet offers the photo.
      while (find.byType(BottomSheet).evaluate().isNotEmpty || find.text('Use photo').evaluate().isNotEmpty) {
        await tester.tapAt(const Offset(10, 10));
        await settle(tester);
        if (find.byType(AreaQuestsScreen).hitTestable().evaluate().isNotEmpty) break;
      }
      await scrollTap(tester, find.bySemanticsLabel(RegExp('^Quest 6: ')));
      expect(find.text('Done · see photo'), findsOneWidget);
    });

    testWidgets('refused location leads to settings, and isn’t asked twice', (tester) async {
      final (_, device) = await start(tester, (_) => (null, LocateProblem.denied));
      expect(find.text('Try again'), findsNothing);
      await tester.tap(find.text('Open settings'));
      await settle(tester);
      expect((device.settings, device.asked), (true, 1));
    });

    testWidgets('too far, unclear and faked are explained', (tester) async {
      final (h, device) = await start(tester, (p) => ((lat: p.lat + 0.0108, lng: p.lng, accuracyM: 8.0, isMocked: false), null));
      expect(find.text('You’re about 1.2 km away. Check in when you get there.'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);
      device.answer = (p) => ((lat: p.lat, lng: p.lng, accuracyM: 400.0, isMocked: false), null);
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.textContaining('Step outside'), findsOneWidget);
      device.answer = (p) => ((lat: p.lat, lng: p.lng, accuracyM: 8.0, isMocked: true), null);
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.text('We couldn’t confirm your location.'), findsOneWidget);
      expect(find.text('Use photo'), findsNothing);
      expect(h.backend.db.userAreaQuestCompletions.where((c) => c.photoPath?.startsWith('file:///photo-') ?? false), isEmpty);
    });

    testWidgets('offline: saved, then sent when back online', (tester) async {
      final (h, _) = await start(tester, _FakeDevice.there);
      final before = done(h);
      h.backend.fault.update(h.backend.fault.settings.copyWith(offline: true));
      h.backend.db.notify(<String>{'faults'});
      await settle(tester);
      await tester.tap(find.text('Use photo'));
      await settle(tester);
      expect(find.textContaining('We’ll check you in when you’re back online'), findsWidgets);
      expect(done(h), before);
      h.backend.fault.update(h.backend.fault.settings.copyWith(offline: false));
      h.backend.db.notify(<String>{'faults'});
      await settle(tester);
      expect(done(h), before + 1);
    });
  });

  testWidgets('Tapping a stamp opens it without an error on any frame; tapping it there is safe', (tester) async {
    final h = await open(tester);
    await h.visit(Routes.stamps);
    await settle(tester);

    Future<void> everyFrame() async {
      for (var i = 0; i < 80; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        expect(tester.takeException(), isNull, reason: 'frame $i');
      }
    }

    final stamp = find.byType(GoldStamp).first;
    await Scrollable.ensureVisible(tester.element(stamp), alignment: 0.5);
    await tester.pump();
    await tester.tap(stamp);
    await everyFrame();
    expect(find.byType(GoldStampScreen), findsOneWidget);

    await tester.tap(find.byType(StampDrop));
    await everyFrame();
    expect(find.byType(GoldStampScreen), findsOneWidget);
  });

  testWidgets('Gold opens once for an area, with the reward and next door', (tester) async {
    final h = await open(tester);
    final db = h.backend.db;
    final area = db.areas.firstWhere((a) => a.slug == 'ghatkopar')!;
    final passport = MockFunctions(h.backend).passport;
    for (final q in db.areaQuests.where((q) => q.areaId == area.id).toList()) {
      passport.complete(SeedIds.rohan, q, QuestCompletionSource.booking);
    }
    await settle(tester);
    expect(find.byType(GoldStampScreen), findsOneWidget);
    expect(find.textContaining('3 of 24 Mumbai areas done'), findsOneWidget);
    expect(find.text('₹200 off your next experience'), findsOneWidget);
    expect(db.userAreaStamps.require('${SeedIds.rohan}|${area.id}').seenCelebration, isTrue);

    await tester.ensureVisible(find.textContaining('Next door: '));
    await tester.pump();
    await tester.tap(find.textContaining('Next door: '));
    await settle(tester);
    expect(find.byType(GoldStampScreen), findsNothing);
    expect(picked(tester).areaId, isNotNull);
    await h.visit(Routes.explore);
    await h.visit(Routes.passport);
    await settle(tester);
    expect(find.byType(GoldStampScreen), findsNothing);
  });

  testWidgets('India view: hidden by default, on with its flag', (tester) async {
    final h = await open(tester, size: const Size(390, 1600));
    expect(find.text('India'), findsNothing);
    h.backend.db.featureFlags.put(const FeatureFlag(key: 'passport_india_view', enabled: true, description: ''));
    h.backend.db.notify(<String>{Tables.featureFlags});
    await settle(tester);
    await tester.tap(find.text('India'));
    await settle(tester);
    expect(find.byType(IndiaMapView), findsOneWidget);
    expect(find.bySemanticsLabel('Pune: coming later'), findsOneWidget);
    expect(find.text('Mumbai · 2 of 24 areas gold'), findsOneWidget);
    await tester.tap(find.text('Vote'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Pune')));
    await settle(tester);
    expect(find.text('You voted for Pune.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^Mumbai, 2 gold')));
    await settle(tester);
    expect(map, findsOneWidget);
  });

  testWidgets('A visitor and a new member can use the map', (tester) async {
    await open(tester, visitor: true);
    expect(find.text('0 gold'), findsOneWidget);
    expect(find.text('Or start with one of these:'), findsOneWidget);
  });

  // Sizes and text scale: any overflow fails the test.
  for (final size in const <Size>[Size(320, 568), Size(360, 740), Size(390, 844), Size(412, 915), Size(800, 1280), Size(844, 390)]) {
    for (final scale in const <double>[1, 1.3, 2]) {
      testWidgets('Every state fits @ ${size.width.toInt()}×${size.height.toInt()} ×$scale', (tester) async {
        final h = await open(tester, size: size, textScale: scale);
        final pick = of(tester).read(passportPickProvider.notifier);
        for (final id in const <String>['ghatkopar', 'kurla', 'colaba']) {
          pick.area(id);
          await settle(tester);
          expect(map, findsOneWidget);
          final credit = tester.getRect(find.textContaining('DataMeet'));
          expect(tester.getRect(map).contains(credit.center), isTrue);
          expect(tester.getRect(find.byType(AreaSheet)).overlaps(credit), isFalse, reason: 'the credit stays in view');
        }
        pick.area('ghatkopar');
        await settle(tester);
        final quests = of(tester).read(areaDetailProvider('ghatkopar')).value!.quests;
        for (final q in quests.where((q) => const <int>{1, 5, 6}.contains(q.sort))) {
          pick.quest(q);
          await settle(tester);
        }
        await h.visit(Routes.area('ghatkopar'));
        await settle(tester);
        for (final sort in const <int>[1, 6, 10]) {
          await scrollTap(tester, find.bySemanticsLabel(RegExp('^Quest $sort: ')));
          expect(find.byType(BottomSheet), findsOneWidget);
          Navigator.of(tester.element(find.byType(BottomSheet))).pop();
          await settle(tester);
        }
        for (final l in passportLocations(h.backend)) {
          await h.visit(l);
          await settle(tester);
          expect(find.byType(ErrorState), findsNothing, reason: l);
        }
      });
    }
  }

  testWidgets('Near you pins activities on the map, nearest first once shared, and opens them', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 1200), distances: true);
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    await h.visit(Routes.passport);
    await settle();
    expect(find.byType(SpotPin), findsNothing, reason: 'quests first');
    final withQuests = tester.getSize(find.byType(CityMapView));
    await tester.tap(find.text('Near you'));
    await settle();
    expect(tester.getSize(find.byType(CityMapView)), withQuests, reason: 'the map keeps its size');
    expect(find.byType(SpotPin), findsWidgets);
    expect(find.text('Activities on the map'), findsOneWidget);
    final mystery = h.backend.db.experiences.firstWhere((e) => e.isMystery);
    if (mystery != null) expect(find.text(mystery.title), findsNothing, reason: 'the mystery stays off the map');
    await tester.ensureVisible(find.text('Use my location'));
    await settle();
    await tester.tap(find.text('Use my location'));
    await settle();
    expect(find.text('Closest to you'), findsOneWidget);
    expect(find.byType(YouDot), findsOneWidget);
    final first = tester.widget<NearbySpotList>(find.byType(NearbySpotList)).spots.first;
    await tester.ensureVisible(find.descendant(of: find.byType(NearbySpotList), matching: find.text(first.title)));
    await tester.tap(find.descendant(of: find.byType(NearbySpotList), matching: find.text(first.title)));
    await settle();
    expect(h.router.routerDelegate.currentConfiguration.last.matchedLocation, Routes.experience(first.slug));
  });
}
