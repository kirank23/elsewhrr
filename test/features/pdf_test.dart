import 'package:elsewhrr/data/enums/enums.dart';
import 'package:elsewhrr/data/mock/mock_database.dart';
import 'package:elsewhrr/data/mock/seed/seed_builder.dart';
import 'package:elsewhrr/data/providers.dart';
import 'package:elsewhrr/features/money/invoice_pdf.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_backend.dart';

void main() {
  testWidgets('Invoice PDF builds with the bundled fonts', (tester) async {
    await tester.runAsync(() async {
      final (b, _, _) = await testBackend();
      await signIn(b, SeedIds.rohan);
      final c = ProviderContainer(overrides: [mockBackendProvider.overrideWithValue(b)]);
      addTearDown(c.dispose);
      final booking = b.db.bookings.all.firstWhere((x) => x.userId == SeedIds.rohan && x.status == BookingStatus.completed);
      final r = await c.read(bookingRepositoryProvider).invoice(booking.id);
      final bytes = await InvoicePdf.build(r.valueOrNull!);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
