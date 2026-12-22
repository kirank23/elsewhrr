import 'package:elsewhrr/core/extensions/string_x.dart';
import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an emoji keeps its size inside a bigger box', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox.square(dimension: 48, child: AppIcon(Icons.place_rounded, size: AppSizes.iconMd)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Image)), const Size.square(AppSizes.iconMd));
  });

  test('things that differ have different pictures', () {
    final icons = <IconData>[
      Icons.local_offer_rounded, // promo codes
      Icons.percent_rounded, // commission and fees
      Icons.event_seat_rounded, // fill empty seats
      Icons.approval_rounded, // stamps
      Icons.verified_rounded, // verified host
      Icons.handshake_rounded, // trial visit
      Icons.favorite_rounded, // wishlist
      Icons.contact_emergency_rounded, // emergency contacts
      Icons.health_and_safety_rounded, // safety
    ];
    final pictures = icons.map(AppIcon.emojiFor).toList();
    expect(pictures, everyElement(isNotNull));
    expect(pictures.toSet(), hasLength(icons.length));
  });

  test('sentences end with a full stop once', () {
    expect('Tea, snacks'.sentence, 'Tea, snacks.');
    expect('Ready?'.sentence, 'Ready?');
    expect('“Loved it.”'.sentence, '“Loved it.”');
    expect(''.sentence, '');
  });
}
