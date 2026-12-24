import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../money/invoice_pdf.dart';

/// One month's earnings and payouts as a PDF.
abstract final class EarningsStatementPdf {
  static String _status(PayoutStatus s) => switch (s) {
        PayoutStatus.onHold => 'On hold',
        PayoutStatus.scheduled => 'Scheduled',
        PayoutStatus.paid => 'Paid',
        PayoutStatus.reversed => 'Reversed',
      };

  static Future<void> share({required Host host, required MonthEarningsVm month, required List<PayoutVm> payouts, required DateTime now}) async {
    final name = DateFormat('MMMM y', 'en_US').format(month.month);
    final doc = pw.Document(title: 'Earnings statement', author: 'Elsewhrr');
    final theme = await InvoicePdf.theme();
    const ink = PdfColor.fromInt(0xFF14171F);
    const muted = PdfColor.fromInt(0xFF5B6472);
    const line = PdfColor.fromInt(0xFFE6EAF0);
    pw.Widget kv(String k, String v, {bool bold = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Row(
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.Text(
                  k,
                  style: pw.TextStyle(color: bold ? ink : muted, fontWeight: bold ? pw.FontWeight.bold : null),
                ),
              ),
              pw.Text(
                v,
                style: pw.TextStyle(color: ink, fontWeight: bold ? pw.FontWeight.bold : null),
              ),
            ],
          ),
        );
    doc.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => <pw.Widget>[
          pw.Text(
            'Elsewhrr',
            style: const pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: ink),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Earnings statement · ${host.displayName}', style: const pw.TextStyle(color: muted)),
          pw.Text('Generated ${now.dayTime}', style: const pw.TextStyle(color: muted)),
          pw.SizedBox(height: 24),
          pw.Text(
            name,
            style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: ink),
          ),
          pw.SizedBox(height: 8),
          kv('Bookings (gross)', InvoicePdf.inr(month.grossPaise)),
          kv('Elsewhrr fee', InvoicePdf.inr(-month.commissionPaise)),
          kv('GST on the fee (18%)', InvoicePdf.inr(-month.feeGstPaise)),
          if (month.linkFeePaise > 0) kv('Payment fees, bookings from your link', InvoicePdf.inr(-month.linkFeePaise)),
          kv('Your share', InvoicePdf.inr(month.sharePaise), bold: true),
          pw.SizedBox(height: 8),
          kv('Paid to you this month', InvoicePdf.inr(month.paidPaise)),
          pw.SizedBox(height: 24),
          pw.Text(
            'Payouts in $name',
            style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: ink),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: <String>['Booking', 'Experience', 'Date', 'Status', 'Amount'],
            data: <List<String>>[
              for (final p in payouts)
                <String>[
                  p.booking.code,
                  p.experienceTitle,
                  (p.payout.paidAt ?? p.payout.releaseAt).longDate,
                  _status(p.payout.status),
                  InvoicePdf.inr(p.payout.amountPaise)
                ],
            ],
            headerStyle: const pw.TextStyle(color: ink, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(color: ink, fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: line),
            cellAlignments: <int, pw.Alignment>{4: pw.Alignment.centerRight},
            border: null,
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'We pay every Friday, for sessions that ended at least 24 hours earlier. Demo statement: no real money has moved.',
            style: const pw.TextStyle(color: muted, fontSize: 9),
          ),
        ],
      ),
    );
    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'elsewhrr-earnings-${month.month.year}-${month.month.month.toString().padLeft(2, '0')}.pdf');
  }
}
