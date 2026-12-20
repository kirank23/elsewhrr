@Tags(<String>['golden'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:elsewhrr/app/app.dart';
import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_backend.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/repositories/auth_repository.dart';
import 'package:elsewhrr/data/repositories/payment_gateway.dart';
import 'package:elsewhrr/domain/discovery/mood.dart';
import 'package:elsewhrr/features/auth/welcome_points.dart';
import 'package:elsewhrr/features/common/avatar_crop_screen.dart';
import 'package:elsewhrr/features/common/customer_providers.dart';
import 'package:elsewhrr/features/common/payment_flow.dart';
import 'package:elsewhrr/features/discover/city_button.dart';
import 'package:elsewhrr/features/discover/weekend_deck.dart';
import 'package:elsewhrr/features/passport/domain/area_progress.dart';
import 'package:elsewhrr/features/passport/domain/area_quest.dart';
import 'package:elsewhrr/features/passport/passport_providers.dart';
import 'package:elsewhrr/features/passport/ui/passport_screen.dart';
import 'package:elsewhrr/features/passport/ui/prize_badge.dart';
import 'package:elsewhrr/features/passport/ui/tier_up.dart';
import 'package:elsewhrr/features/states/splash_screen.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/host_admin_test.dart' show upcomingGuest;
import '../support/app_harness.dart';
import '../support/booking_states.dart';
import '../support/safety_states.dart';

/// BUILD_PROMPT §12 goldens: six key screens at three sizes.
/// Regenerate with: flutter test --update-goldens --tags golden
class GoldenScreen {
  const GoldenScreen(this.name, this.userId, this.location, {this.hostMode = false});

  final String name;

  /// Null for a signed-out visitor.
  final String? userId;
  final String Function(MockBackend b) location;
  final bool hostMode;
}

String koliDealSlot(MockBackend b) {
  final koli = b.db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!;
  final now = b.clock.now();
  final slots = b.db.slots.where((s) => s.experienceId == koli.id && s.startsAt.isAfter(now) && s.status == SlotStatus.open).toList()
    ..sort((a, c) => a.startsAt.compareTo(c.startsAt));
  return slots.first.id;
}

final List<GoldenScreen> screens = <GoldenScreen>[
  GoldenScreen('home', SeedIds.rohan, (_) => Routes.explore),
  GoldenScreen('experience_details', SeedIds.rohan, (_) => Routes.experience('koli-village-sunrise-walk')),
  GoldenScreen('checkout', SeedIds.rohan, (b) => Routes.checkout(koliDealSlot(b))),
  GoldenScreen('passport', SeedIds.rohan, (_) => Routes.passport),
  GoldenScreen('host_dashboard', SeedIds.ravi, (_) => Routes.host, hostMode: true),
  GoldenScreen('admin_commission', SeedIds.asha, (_) => Routes.adminCommission),
];

const Map<String, Size> sizes = <String, Size>{'360x800': Size(360, 800), '430x932': Size(430, 932), '820x1180': Size(820, 1180)};

/// DESIGN_SYSTEM §8: these screens also at phone widths and large text.
const Set<String> scaledScreens = <String>{'home', 'checkout', 'passport', 'host_dashboard'};
const Map<String, Size> scaledSizes = <String, Size>{'320x690': Size(320, 690), '390x844': Size(390, 844)};

void main() {
  Future<void> capture(WidgetTester tester, GoldenScreen s, Size size, double textScale, String file) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final h = await AppHarness.pump(tester, userId: s.userId, hostMode: s.hostMode, size: size, textScale: textScale);
    await h.visit(s.location(h.backend));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/$file.png'));
  }

  for (final s in screens) {
    for (final size in sizes.entries) {
      testWidgets('${s.name} @ ${size.key}', (tester) => capture(tester, s, size.value, 1, '${s.name}_${size.key}'));
    }
  }
  for (final s in screens.where((s) => scaledScreens.contains(s.name))) {
    for (final size in scaledSizes.entries) {
      for (final scale in <double>[1, 1.3]) {
        testWidgets('${s.name} @ ${size.key} x$scale', (tester) => capture(tester, s, size.value, scale, '${s.name}_${size.key}_x$scale'));
      }
    }
  }
  // Entry: what a visitor sees before signing in.
  for (final s in <GoldenScreen>[
    GoldenScreen('welcome', null, (_) => Routes.welcome),
    GoldenScreen('login_to_book', null, (_) => Routes.signIn(reason: SignInReason.book)),
    GoldenScreen('home_visitor', null, (_) => Routes.explore),
    GoldenScreen('trips_visitor', null, (_) => Routes.trips),
    GoldenScreen('passport_visitor', null, (_) => Routes.passport),
  ]) {
    testWidgets('${s.name} @ 390x844', (tester) => capture(tester, s, const Size(390, 844), 1, '${s.name}_390x844'));
    testWidgets('${s.name} @ 320x690 x1.3', (tester) => capture(tester, s, const Size(320, 690), 1.3, '${s.name}_320x690_x1.3'));
  }
  // Admin web (Step 6): a desktop with the sidebar, and a phone.
  for (final (name, route) in <(String, String)>[
    ('admin_overview', Routes.admin),
    ('admin_payment_issues', Routes.adminPayments),
    ('admin_payouts', Routes.adminPayouts),
    ('admin_home_ranking', Routes.adminRanking),
    ('admin_weekend_drop', Routes.adminWeekendDrop),
    ('admin_applications', Routes.adminApplications),
  ]) {
    final s = GoldenScreen(name, SeedIds.asha, (_) => route);
    testWidgets('$name @ 1280x1600', (tester) => capture(tester, s, const Size(1280, 1600), 1, '${name}_1280x1600'));
    testWidgets('$name @ 390x2400', (tester) => capture(tester, s, const Size(390, 2400), 1, '${name}_390x2400'));
  }
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390x844'), (const Size(320, 690), 1.3, '320x690_x1.3')]) {
    testWidgets('profile_setup @ $name', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final h = await AppHarness.pump(tester, size: size, textScale: scale);
      h.backend.db.profiles.update(SeedIds.rohan, (p) => p.copyWith(fullName: ''));
      await h.backend.setSession(AppSession(userId: SeedIds.rohan, phoneE164: null, roles: const <AppRole>{AppRole.customer}, needsProfileSetup: true));
      await h.visit(Routes.setup);
      await tester.enterText(find.byType(TextField).first, 'Rohan');
      FocusManager.instance.primaryFocus?.unfocus();
      for (final label in <String>['Treks', 'Food']) {
        await tester.pump(const Duration(seconds: 1));
        await Scrollable.ensureVisible(tester.element(find.text(label)), alignment: 0.5);
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text(label));
      }
      await tester.ensureVisible(find.byType(StepBar));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/profile_setup_$name.png'));
    });
  }
  // Booking: each screen in the state a guest meets it in, tall enough to show
  // all of it.
  for (final (name, height, prepare) in <(String, double, Future<(String, Object?)> Function(BookingStates))>[
    ('pick_date', 844, (s) async => (Routes.pickDate(koliSlug), null)),
    (
      'pick_date_full',
      844,
      (s) async {
        final slot = s.sessions.first.slot;
        s.b.db.slots.put(slot.copyWith(seatsBooked: slot.capacity, status: SlotStatus.full));
        return (Routes.pickDate(koliSlug, slotId: slot.id), null);
      },
    ),
    ('payment_processing', 844, (s) async => (Routes.payment((await s.order()).order!.orderId), null)),
    (
      'payment_pending',
      844,
      (s) async {
        final o = (await s.order(guests: 4)).order!;
        final p = s.b.db.payments.firstWhere((p) => p.gatewayOrderId == o.orderId)!;
        s.b.db.payments.put(p.copyWith(method: PaymentMethodType.upiId));
        return (Routes.payment(o.orderId), const PaymentHint(needsApproval: true, payTo: 'rohan@okhdfc'));
      },
    ),
    (
      'payment_failed',
      844,
      (s) async {
        final o = (await s.order()).order!;
        await s.pay(o, PaymentOutcomeKind.failure);
        return (Routes.payment(o.orderId), null);
      },
    ),
    ('split_waiting', 1000, (s) async => (Routes.splitWaiting(s.fixedCode(await s.split())), null)),
    (
      'friend_pay',
      844,
      (s) async {
        final link = s.links(await s.split()).last;
        await s.b.setSession(null);
        return (Routes.pay(s.token(link)), null);
      },
    ),
    ('manage_booking', 1500, (s) async => (Routes.booking(s.fixedCode(await s.split(friendsPaid: 3))), null)),
    (
      'manage_closed',
      1500,
      (s) async {
        final x = await s.confirmed();
        return (Routes.booking(s.fixedCode(x.copyWith(allowCancellation: false, allowDateChange: false))), null);
      },
    ),
    (
      'reschedule',
      844,
      (s) async {
        final days = s.sessions;
        final x = await s.confirmed();
        s
          ..price(days[1].slot, 79900)
          ..price(days[2].slot, 99900);
        return (Routes.changeDate(s.fixedCode(x)), null);
      },
    ),
    ('booking_cancelled', 1000, (s) async => (Routes.bookingCancelled(s.fixedCode(await s.cancelled())), null)),
  ]) {
    for (final (width, scale, size) in <(double, double, String)>[(390, 1, '390'), (320, 1.3, '320_x1.3')]) {
      testWidgets('$name @ $size', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: Size(width, scale > 1 ? height * 1.5 : height), textScale: scale);
        final (location, extra) = (await tester.runAsync(() => prepare(BookingStates(h.backend))))!;
        await h.visit(location);
        if (extra != null) h.router.go(location, extra: extra);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/${name}_$size.png'));
      });
    }
  }
  // Safety, messages and privacy.
  for (final (name, height, prepare) in <(String, double, Future<String> Function(SafetyStates))>[
    ('trip_day', 1500, (s) async => Routes.tripDay(SafetyStates.code)),
    ('sos', 844, (s) async => Routes.sos(SafetyStates.code)),
    (
      'sos_sent',
      844,
      (s) async {
        await s.raise();
        return Routes.sos(SafetyStates.code);
      },
    ),
    (
      'inbox',
      844,
      (s) async {
        await s.openGroup();
        return Routes.messages;
      },
    ),
    ('guest_chat', 844, (s) async => Routes.thread(s.chatId)),
    ('group_chat', 844, (s) async => Routes.thread(await s.openGroup())),
    (
      'report',
      1000,
      (s) async => Routes.report(ReportTarget.message, s.b.db.messages.firstWhere((m) => m.conversationId == s.chatId && m.senderId == SeedIds.ravi)!.id),
    ),
    ('blocked_people', 600, (s) async => Routes.blockedPeople),
    ('data_privacy', 1850, (s) async => Routes.privacy),
  ]) {
    for (final (width, scale, size) in <(double, double, String)>[(390, 1, '390'), (320, 1.3, '320_x1.3')]) {
      testWidgets('$name @ $size', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: Size(width, scale > 1 ? height * 1.5 : height), textScale: scale);
        await h.visit((await tester.runAsync(() => prepare(SafetyStates(h.backend))))!);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/${name}_$size.png'));
      });
    }
  }
  // Discovery.
  for (final (name, height, location) in <(String, double, String)>[
    ('home_full', 2560, Routes.explore),
    ('see_all', 1300, Routes.seeAll('forYou')),
    ('see_all_quest', 700, Routes.seeAll('quest', area: 'colaba')),
  ]) {
    for (final (width, scale, size) in <(double, double, String)>[(390, 1, '390'), (320, 1.3, '320_x1.3')]) {
      testWidgets(
        '$name @ $size',
        (tester) => capture(tester, GoldenScreen(name, SeedIds.rohan, (_) => location), Size(width, scale > 1 ? height * 1.4 : height), scale, '${name}_$size'),
      );
    }
  }
  // Every shared widget, selected and unselected.
  for (final (width, height) in <(double, double)>[(320, 4400), (390, 3800)]) {
    for (final scale in <double>[1, 1.3]) {
      testWidgets('widgets @ ${width.toInt()} x$scale', (tester) {
        final s = GoldenScreen('widgets', SeedIds.rohan, (_) => Routes.designSystem);
        return capture(tester, s, Size(width, height), scale, 'widgets_${width.toInt()}_x$scale');
      });
    }
  }
  // Host screens from the flow fixes (Step 5).
  String evening(MockBackend b) => b.db.experiences.firstWhere((e) => e.slug == 'koli-village-evening-walk')!.id;
  for (final (name, height, location) in <(String, double, String Function(MockBackend))>[
    ('host_listings', 1500, (_) => Routes.hostListings),
    ('host_reviews', 1500, (_) => Routes.hostReviews),
    ('host_listing_basics', 1300, (b) => Routes.editListing(evening(b), step: 1)),
    ('host_listing_photos', 1300, (b) => Routes.editListing(evening(b), step: 3)),
    ('host_listing_price', 1300, (b) => Routes.editListing(evening(b), step: 4)),
    ('host_payout', 1100, (_) => Routes.hostPayout),
    ('host_cancel_session', 1400, (b) => Routes.cancelSession(upcomingGuest(b).$1.id)),
  ]) {
    for (final (width, scale, size) in <(double, double, String)>[(390, 1, '390'), (320, 1.3, '320_x1.3')]) {
      testWidgets(
        '$name @ $size',
        (tester) =>
            capture(tester, GoldenScreen(name, SeedIds.ravi, location, hostMode: true), Size(width, scale > 1 ? height * 1.4 : height), scale, '${name}_$size'),
      );
    }
  }
  // Tall enough for the whole welcome screen, down to the legal line.
  testWidgets(
    'welcome_full @ 390',
    (tester) => capture(tester, GoldenScreen('welcome_full', null, (_) => Routes.welcome), const Size(390, 1040), 1, 'welcome_full_390'),
  );
  // The moving pictures on Welcome, frame by frame: first and last must match.
  testWidgets('welcome_scenes frames', (tester) async {
    tester.view
      ..physicalSize = const Size(1230, 2464)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ColoredBox(
        color: AppColors.bg,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              for (final scene in WelcomeScene.values)
                Row(
                  children: <Widget>[
                    for (final t in <double>[0, 0.06, 0.2, 0.45, 0.7, 1])
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: CustomPaint(size: const Size(195, 214), painter: ScenePainter(scene, AlwaysStoppedAnimation<double>(t))),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byType(ColoredBox).first, matchesGoldenFile('files/welcome_scenes.png'));
  });
  // Bronze, silver and gold, frame by frame, then as they look before they're
  // earned.
  testWidgets('prize_badges frames', (tester) async {
    tester.view
      ..physicalSize = const Size(960, 480)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ColoredBox(
        color: AppColors.surface,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              for (final tier in const <Tier>[Tier.bronze, Tier.silver, Tier.gold])
                Row(
                  children: <Widget>[
                    for (final t in <double>[0, 0.09, 0.2, 0.45, 0.7, 1])
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: CustomPaint(size: const Size.square(117), painter: PrizePainter(tier, AlwaysStoppedAnimation<double>(t))),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: CustomPaint(size: const Size.square(117), painter: PrizePainter(tier, kAlwaysDismissedAnimation, earned: false)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byType(ColoredBox).first, matchesGoldenFile('files/prize_badges.png'));
  });
  // Screens changed on 20 December, as people see them.
  for (final (name, route, text, height) in const <(String, String, String?, double)>[
    ('my_qr', Routes.addFriends, 'My QR', 844),
    ('scan_qr', Routes.addFriends, 'Scan QR', 844),
    ('squad', Routes.squad, null, 1000),
    ('stamps', Routes.stamps, null, 844),
    ('profile_full', Routes.profile, null, 1900),
    ('notifications_empty', Routes.notifications, null, 844),
    ('payments_empty', Routes.payments, null, 844),
  ]) {
    testWidgets('$name @ 390', (tester) async {
      final h = await AppHarness.pump(tester, userId: name == 'payments_empty' ? SeedIds.kabir : SeedIds.rohan, size: Size(390, height));
      if (name == 'notifications_empty') {
        for (final n in h.backend.db.notifications.all.toList()) {
          h.backend.db.notifications.remove(n.pk);
        }
      }
      await h.visit(route);
      if (text != null) await tester.tap(find.text(text));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('files/${name}_390.png'));
    });
  }
  testWidgets('avatar_photo', (tester) async {
    tester.view
      ..physicalSize = const Size(200, 200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A dark photo on every side, as after cropping.
    final file = File('${Directory.systemTemp.createTempSync().path}/photo.png');
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      ScenePainter(WelcomeScene.sail, kAlwaysDismissedAnimation).paint(Canvas(recorder), const Size(512, 512));
      final image = await recorder.endRecording().toImage(512, 512);
      file.writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
    // Reading the file needs real time, from the first frame on.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ColoredBox(
            color: AppColors.surface,
            child: Center(
              child: Avatar(name: 'Rohan', url: Uri.file(file.path).toString(), size: 160),
            ),
          ),
        ),
      );
      RawImage shown() => tester.widget<RawImage>(find.byType(RawImage));
      for (var i = 0; i < 100 && shown().image == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
      expect(shown().image, isNotNull);
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('files/avatar_photo.png'));
  });
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('host_meeting_spot @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.ravi, hostMode: true, size: size, textScale: scale);
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.pump();
        await tester.tap(find.text(text));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await h.visit(Routes.editListing(h.backend.db.experiences.firstWhere((e) => e.slug == 'koli-village-sunrise-walk')!.id, step: 1));
      await tester.pump(const Duration(seconds: 1));
      await tap('Change');
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/host_meeting_spot_$name.png'));
      await tap('Set it again');
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/host_meeting_spot_empty_$name.png'));
    });
  }
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('scratch_cards @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      Future<void> wait() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      await h.visit(Routes.promoCodes);
      await wait();
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/scratch_list_$name.png'));
      await tester.tap(find.text('Scratch to reveal').first);
      await wait();
      final card = tester.getRect(find.byType(ScratchCard));
      final finger = await tester.startGesture(card.centerLeft + const Offset(30, 20));
      await finger.moveTo(card.center + const Offset(0, -30));
      await finger.moveTo(card.center + const Offset(60, 40));
      await finger.up();
      await tester.pump();
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/scratch_half_$name.png'));
      await tester.tap(find.text('Show it without scratching'));
      await wait();
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/scratch_open_$name.png'));
    });
  }
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('notifications_unread @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.notifications);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Mark as read'), findsOneWidget);
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/notifications_unread_$name.png'));
    });
  }
  testWidgets('tier_up @ 390', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    await h.visit(Routes.passport);
    unawaited(TierUpSheet.show(tester.element(find.byType(PassportScreen)), Tier.silver, 'Silver in Ghatkopar · 4 more to gold'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('files/tier_up_390.png'));
  });
  testWidgets('avatar_crop @ 390', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recorder = ui.PictureRecorder();
    ScenePainter(WelcomeScene.sail, kAlwaysDismissedAnimation).paint(Canvas(recorder), const Size(800, 600));
    final image = (await tester.runAsync(() => recorder.endRecording().toImage(800, 600)))!;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: AvatarCropScreen(image: image),
      ),
    );
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('files/avatar_crop_390.png'));
  });
  // My trips with nothing in it, tab by tab.
  for (final tab in <String>['Upcoming', 'Past', 'Cancelled']) {
    for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390x844'), (const Size(320, 690), 1.3, '320x690_x1.3')]) {
      testWidgets('trips_empty ${tab.toLowerCase()} @ $name', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final h = await AppHarness.pump(tester, userId: SeedIds.kabir, size: size, textScale: scale);
        await h.visit(Routes.trips);
        await tester.tap(find.text(tab));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/trips_empty_${tab.toLowerCase()}_$name.png'));
      });
    }
  }
  // The welcome illustrations, frame by frame: first and last must match.
  testWidgets('welcome_points frames', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ColoredBox(
        color: AppColors.bg,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              for (final art in PointArt.values)
                Row(
                  children: <Widget>[
                    for (final t in <double>[0, 0.1, 0.3, 0.5, 0.6, 0.7, 0.85, 1])
                      SizedBox.square(
                        dimension: 160,
                        child: Center(
                          child: Transform.scale(scale: 4.3, child: PointArtView(art, t: t)),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byType(ColoredBox).first, matchesGoldenFile('files/welcome_points.png'));
  });
  // The city pin's hop, frame by frame: first and last must match.
  testWidgets('city_pin frames', (tester) async {
    tester.view
      ..physicalSize = const Size(960, 160)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ColoredBox(
        color: AppColors.surface,
        child: Row(
          textDirection: TextDirection.ltr,
          children: <Widget>[
            for (final t in <double>[0, 0.09, 0.25, 0.38, 0.5, 0.7, 0.85, 1])
              SizedBox(
                width: 120,
                child: Center(
                  child: Transform.scale(scale: 4, child: PinView(t: t)),
                ),
              ),
          ],
        ),
      ),
    );
    await expectLater(find.byType(ColoredBox).first, matchesGoldenFile('files/city_pin.png'));
  });
  // Moving icons, frame by frame: first and last must match.
  testWidgets('icon_motion frames', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget icon(IconData i) => Icon(i, size: 22, color: AppColors.ink);
    await tester.pumpWidget(
      ColoredBox(
        color: AppColors.surface,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              for (final frame in <Widget Function(double t)>[
                (t) => HeartView(saved: false, idle: t),
                (t) => HeartView(saved: true, t: t),
                (t) => RingingBell.frame(t, const Icon(Icons.notifications_none_rounded, size: 22, color: AppColors.ink), loud: true),
                (t) => HeartPopView(t: t, size: 26),
                (t) => RingingBell.frame(t, icon(Icons.notifications_none_rounded)),
                (t) => FlickeringFlame.frame(t, size: 22),
                (t) => TabIcon.frame(TabMotion.spin, t, icon(Icons.explore_rounded)),
                (t) => TabIcon.frame(TabMotion.twinkle, t, icon(Icons.auto_awesome)),
                (t) => TabIcon.frame(TabMotion.turn, t, icon(Icons.workspace_premium)),
                (t) => TabIcon.frame(TabMotion.wave, t, icon(Icons.confirmation_number)),
              ])
                Row(
                  children: <Widget>[
                    for (final t in <double>[0, 0.1, 0.2, 0.35, 0.5, 0.65, 0.8, 1])
                      SizedBox.square(
                        dimension: 100,
                        child: Center(child: Transform.scale(scale: 2.5, child: frame(t))),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(find.byType(ColoredBox).first, matchesGoldenFile('files/icon_motion.png'));
  });
  // The swipe deck: at rest, then mid-drag each way.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 1000), 1, '390'), (const Size(320, 1060), 1.3, '320_x1.3')]) {
    testWidgets('swipe_deck @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('Swipe'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_deck_$name.png'));
      for (final (dx, way) in <(double, String)>[(130, 'save'), (-130, 'skip')]) {
        final g = await tester.startGesture(Offset(size.width / 2, 600));
        for (var i = 0; i < 10; i++) {
          await g.moveBy(Offset(dx / 10, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_deck_${way}_$name.png'));
        await g.cancel();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pump(const Duration(seconds: 5));
    });
  }
  // Swipe with a day and price, then a mood with every card skipped.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 1000), 1, '390'), (const Size(320, 1060), 1.3, '320_x1.3')]) {
    testWidgets('swipe_filters @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text).first);
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text(text).first);
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
      }

      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      await tap('Tomorrow');
      await tap('Under ₹1,000');
      await tap('Swipe');
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_filters_$name.png'));
      while (find.bySemanticsLabel('Skip').hitTestable().evaluate().isNotEmpty) {
        await tester.tap(find.bySemanticsLabel('Skip'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_filters_end_$name.png'));
      await tap('List');
      await tap('Swipe');
      for (final m in Mood.values) {
        await tap(m.label);
        if (find.text('You’ve seen them all').evaluate().isNotEmpty) break;
      }
      expect(find.text('You’ve seen them all'), findsOneWidget);
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_filters_seen_$name.png'));
    });
  }
  // Cards with both a reason and an offer.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('home_offers @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      await tester.ensureVisible(find.text('Offers'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Offers'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/home_offers_$name.png'));
    });
  }
  // A listing that has just gone live, with and without an offer.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('home_new @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      final db = h.backend.db;
      for (final e in db.experiences.all) {
        db.experiences.put(e.copyWith(createdAt: h.backend.now.subtract(const Duration(days: 2))));
      }
      await h.visit(Routes.explore);
      await tester.pump(const Duration(seconds: 2));
      await tester.ensureVisible(find.text('Offers'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Offers'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.byWidgetPredicate((w) => w is PhotoTag && w.text == 'New'), findsWidgets);
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/home_new_$name.png'));
    });
    testWidgets('swipe_new @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      final db = h.backend.db;
      for (final e in db.experiences.all) {
        db.experiences.put(e.copyWith(createdAt: h.backend.now.subtract(const Duration(days: 2))));
      }
      await h.visit(Routes.explore);
      // Home loaded before the dates changed.
      ProviderScope.containerOf(tester.element(find.byType(AppScaffold).last)).invalidate(homeFeedProvider);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('Swipe'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.descendant(of: find.byType(WeekendDeck), matching: find.byWidgetPredicate((w) => w is PhotoTag && w.text == 'New')), findsWidgets);
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/swipe_new_$name.png'));
    });
  }
  // The Passport map: an area, a pin, its quests, the stamp and the list.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(360, 740), 1, '360x740'), (const Size(320, 690), 1.3, '320x690_x1.3')]) {
    testWidgets('passport map @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      Future<void> shot(String what) async {
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/passport_${what}_$name.png'));
      }

      await h.visit(Routes.passport);
      await shot('city');
      final pick = ProviderScope.containerOf(tester.element(find.byType(PassportScreen))).read(passportPickProvider.notifier);
      pick.area('ghatkopar');
      await shot('area');
      pick.quest(AreaQuest(id: SeedIds.areaQuest('ghatkopar', 5), areaId: 'ghatkopar', sort: 5, title: '', kind: QuestKind.booked, meta: ''));
      await shot('pin');
      await h.visit(Routes.area('ghatkopar'));
      await shot('quests');
      for (final (sort, what) in const <(int, String)>[(1, 'quest_done'), (6, 'quest_open')]) {
        final row = find.bySemanticsLabel(RegExp('^Quest $sort: '));
        await Scrollable.ensureVisible(tester.element(row), alignment: 0.5);
        await tester.pump();
        await tester.tap(row);
        await shot(what);
        Navigator.of(tester.element(find.byType(BottomSheet))).pop();
        await tester.pump(const Duration(seconds: 1));
      }
      await h.visit(Routes.goldStamp('colaba'));
      await shot('gold');
      await h.visit(Routes.stamps);
      await shot('stamps');
    });
  }
  testWidgets('passport story card', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StoryCard(
            stamp: AreaStamp(areaId: 'ghatkopar', areaName: 'Ghatkopar', cityName: 'Mumbai', goldAt: DateTime.utc(2026, 12, 19)),
            areaName: 'Ghatkopar',
            quests: 10,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await expectLater(find.byType(StoryCard), matchesGoldenFile('files/passport_story.png'));
  });
  // Plan my weekend: the form, the wait and the plans.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 1100), 1, '390'), (const Size(320, 1500), 1.3, '320_x1.3')]) {
    testWidgets('plan_flow @ $name', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.plan);
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(find.text('Plan it'));
      await tester.pump(const Duration(seconds: 1));
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/plan_form_$name.png'));
      await tester.tap(find.text('Plan it'));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/plan_wait_$name.png'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.byWidgetPredicate((w) => w is Sticker && w.text == 'Plan 1'), findsOneWidget);
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/plan_result_$name.png'));
    });
  }
  // The date and price sheets behind Home's chips.
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    for (final chip in <String>['Date', 'Price']) {
      testWidgets('home_filter ${chip.toLowerCase()} @ $name', (tester) async {
        final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
        await h.visit(Routes.explore);
        await tester.pump(const Duration(seconds: 2));
        await tester.ensureVisible(find.text(chip));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text(chip));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/home_filter_${chip.toLowerCase()}_$name.png'));
      });
    }
  }
  for (final (size, scale, name) in <(Size, double, String)>[(const Size(390, 844), 1, '390'), (const Size(320, 690), 1.3, '320_x1.3')]) {
    testWidgets('category_picker @ $name', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.explore);
      await tester.tap(find.bySemanticsLabel('Categories'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await expectLater(find.byType(ElsewhrrApp), matchesGoldenFile('files/category_picker_$name.png'));
    });
  }
  // Splash with the stacked logo, before the app has loaded.
  for (final (size, name) in <(Size, String)>[(const Size(390, 844), '390x844'), (const Size(820, 1180), '820x1180')]) {
    testWidgets('splash @ $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var done = 0;
      await tester.pumpWidget(SplashApp(onIntroDone: () => done++));
      await tester.pump();
      await tester.pump();
      for (final (step, at) in <(int, int)>[(140, 140), (560, 700), (210, 910)]) {
        await tester.pump(Duration(milliseconds: step));
        if (size.width == 390) await expectLater(find.byType(SplashApp), matchesGoldenFile('files/splash_intro_${at}ms.png'));
      }
      expect(done, 0);
      await tester.pump(const Duration(seconds: 1));
      expect(done, 1);
      await expectLater(find.byType(SplashApp), matchesGoldenFile('files/splash_$name.png'));
    });
  }
}
