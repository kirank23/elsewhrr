import 'dart:ui' as ui;

import 'package:elsewhrr/app/routes.dart';
import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/repositories/auth_repository.dart';
import 'package:elsewhrr/features/common/avatar_crop_screen.dart';
import 'package:elsewhrr/features/social/friend_qr.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  Future<void> settle(WidgetTester tester, [int times = 6]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  for (final (size, scale) in const <(Size, double)>[(Size(390, 844), 1), (Size(320, 690), 1.3)]) {
    testWidgets('Squad: the owner removes, adds back, renames and deletes, then starts another @ ${size.width} x$scale', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      final db = h.backend.db;
      final old = db.squads.all.single;
      int members() => db.squadMembers.where((m) => m.squadId == old.id).length;
      final before = members();
      await h.visit(Routes.squad);
      await tap(tester, find.byWidgetPredicate((w) => w is AppIconButton && w.label.startsWith('Remove ')).first);
      await tap(tester, find.text('Remove'));
      expect(members(), before - 1);

      await settle(tester, 20);
      await tap(tester, find.text('Add friends'));
      expect(find.byType(CheckboxListTile), findsWidgets);
      await tap(tester, find.byType(CheckboxListTile).first);
      await tap(tester, find.text('Add 1 to squad'));
      expect(members(), before);
      expect(db.notifications.where((n) => n.title == 'Rohan added you to ${old.name}'), hasLength(1));

      await tap(tester, find.text('Edit'));
      await tester.enterText(find.byType(TextField), 'Monsoon Crew');
      await tap(tester, find.text('Save'));
      expect(db.squads.require(old.id).name, 'Monsoon Crew');
      expect(find.text('Monsoon Crew'), findsOneWidget);

      await tap(tester, find.text('Delete squad'));
      await tap(tester, find.text('Delete'));
      expect(db.squads.all, isEmpty);
      expect(db.squadMembers.all, isEmpty);
      expect(find.text('No squad yet'), findsOneWidget);

      await settle(tester, 20);
      await tap(tester, find.text('Start a squad'));
      await tap(tester, find.text('Start the squad'));
      expect(find.textContaining('Pick a name'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Vada Pav Club');
      await settle(tester);
      await tap(tester, find.byType(CheckboxListTile).first);
      await tap(tester, find.text('Start the squad'));
      expect(db.squads.all.single.name, 'Vada Pav Club');
      expect(db.squads.all.single.ownerId, SeedIds.rohan);
      expect(db.squadMembers.all, hasLength(2));
      expect(find.text('Vada Pav Club'), findsOneWidget);
    });
  }

  testWidgets('Squad: a member can leave but not manage it', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    final db = h.backend.db;
    final squad = db.squads.all.single;
    final other = db.squadMembers.firstWhere((m) => m.userId != SeedIds.rohan)!.userId;
    db.squads.put(squad.copyWith(ownerId: other));
    await h.visit(Routes.squad);
    expect(find.text('Delete squad'), findsNothing);
    expect(find.text('Add friends'), findsNothing);
    await tap(tester, find.text('Leave squad'));
    await tap(tester, find.text('Leave'));
    expect(db.squads.all, hasLength(1));
    expect(db.squadMembers.firstWhere((m) => m.userId == SeedIds.rohan), isNull);
  });

  for (final (size, scale) in const <(Size, double)>[(Size(390, 844), 1), (Size(320, 568), 1.3)]) {
    testWidgets('My QR and the scanner fit, and lead to each other @ ${size.width} x$scale', (tester) async {
      final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: size, textScale: scale);
      await h.visit(Routes.addFriends);
      await tap(tester, find.text('My QR'));
      final me = h.backend.db.profiles.require(SeedIds.rohan);
      expect(tester.widget<QrCard>(find.byType(QrCard)).data, FriendCode.of(me.username));
      await tap(tester, find.text('Scan'));
      expect(find.byType(FriendScannerSheet), findsOneWidget);
      await tap(tester, find.text('Show my QR'));
      expect(find.byType(QrCard), findsOneWidget);
    });
  }

  test('Only friend codes are read as friends', () {
    expect(FriendCode.username(FriendCode.of('neha')), 'neha');
    expect(FriendCode.username('https://example.com/neha'), isNull);
    expect(FriendCode.username(FriendCode.prefix), isNull);
  });

  testWidgets('Toasts sit just above the bottom bar, on tabs, pages and bars in the page', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan);
    Future<void> check(String location, Finder bar) async {
      await h.visit(location);
      Toast.show(tester.element(bar), 'Saved');
      await settle(tester, 4);
      final toast = tester.getRect(find.ancestor(of: find.text('Saved'), matching: find.byType(Material)).first);
      final gap = tester.getRect(bar).top - toast.bottom;
      expect(gap, inInclusiveRange(0, 24), reason: location);
      await settle(tester, 20);
    }

    await check(Routes.explore, find.byType(FloatingPillNav).hitTestable());
    await check(Routes.squad, find.byType(FloatingPillNav).hitTestable());
    final e = h.backend.db.experiences.firstWhere((e) => e.status == ExperienceStatus.live && h.backend.nextOpenSlot(e.id) != null)!;
    await check(Routes.pickDate(e.slug), find.byType(BookBar).hitTestable());
  });

  testWidgets('Sign-up: the cities line up with the page’s left edge', (tester) async {
    final h = await AppHarness.pump(tester, userId: SeedIds.rohan, size: const Size(390, 844));
    await h.backend.setSession(AppSession(userId: SeedIds.rohan, phoneE164: null, roles: const <AppRole>{AppRole.customer}, needsProfileSetup: true));
    await h.visit(Routes.setup);
    await settle(tester);
    final mumbai = find.ancestor(of: find.text('Mumbai'), matching: find.byType(Wrap)).first;
    final chips = find.descendant(of: mumbai, matching: find.byType(AppChip));
    final lefts = <double>[for (var i = 0; i < chips.evaluate().length; i++) tester.getTopLeft(chips.at(i)).dx]..sort();
    expect(lefts.first, AppSpacing.page);
  });

  testWidgets('Cropping saves the square under the circle', (tester) async {
    Future<ui.Image> picture() async {
      // Left half red, right half blue, twice as wide as tall.
      final r = ui.PictureRecorder();
      Canvas(r)
        ..drawRect(const Rect.fromLTWH(0, 0, 400, 400), Paint()..color = const Color(0xFFFF0000))
        ..drawRect(const Rect.fromLTWH(400, 0, 400, 400), Paint()..color = const Color(0xFF0000FF));
      return r.endRecording().toImage(800, 400);
    }

    final image = (await tester.runAsync(picture))!;
    Uint8List? saved;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await Navigator.of(context).push(MaterialPageRoute<Uint8List>(builder: (_) => AvatarCropScreen(image: image))),
            child: const Text('open'),
          ),
        ),
      ),
    );
    Future<(Color, Color)> crop({Offset? drag}) async {
      saved = null;
      await tester.tap(find.text('open'));
      await settle(tester);
      if (drag != null) {
        await tester.drag(find.byType(InteractiveViewer), drag);
        await settle(tester);
      }
      await tester.tap(find.text('Use photo'));
      await tester.runAsync(() async {
        for (var i = 0; i < 100 && saved == null; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      await settle(tester);
      return (await tester.runAsync(() async {
        final frame = await (await ui.instantiateImageCodec(saved!)).getNextFrame();
        expect((frame.image.width, frame.image.height), (512, 512));
        final px = (await frame.image.toByteData())!;
        Color at(int x) => Color.fromARGB(255, px.getUint8((256 * 512 + x) * 4), 0, px.getUint8((256 * 512 + x) * 4 + 2));
        return (at(20), at(490));
      }))!;
    }

    const red = Color(0xFFFF0000), blue = Color(0xFF0000FF);
    expect(await crop(), (red, blue), reason: 'the middle to begin with');
    expect(await crop(drag: const Offset(2000, 0)), (red, red), reason: 'dragged to the left edge');
  });
}
