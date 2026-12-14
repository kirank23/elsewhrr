import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';

/// Builds and opens booking invoices. GST fields are placeholders until the
/// company's GSTIN is registered.
abstract final class InvoicePdf {
  static String _inr(int paise) {
    final neg = paise < 0;
    final abs = paise.abs();
    final rupees = Money.groupIndian(abs ~/ 100);
    final p = abs % 100;
    return '${neg ? '-' : ''}INR $rupees${p == 0 ? '' : '.${p.toString().padLeft(2, '0')}'}';
  }

  static Future<pw.ThemeData> _theme() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
    return pw.ThemeData.withFont(base: regular, bold: bold);
  }

  static Future<Uint8List> build(InvoiceVm inv) async {
    final d = inv.detail;
    final b = d.booking;
    final doc = pw.Document(title: 'Invoice ${inv.invoiceNumber}', author: 'Wanderture');
    final theme = await _theme();
    const ink = PdfColor.fromInt(0xFF14171F);
    const muted = PdfColor.fromInt(0xFF5B6472);
    const line = PdfColor.fromInt(0xFFE6EAF0);

    pw.Widget row(String label, String value, {bool bold = false}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: <pw.Widget>[
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(color: bold ? ink : muted, fontWeight: bold ? pw.FontWeight.bold : null),
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(color: ink, fontWeight: bold ? pw.FontWeight.bold : null),
          ),
        ],
      ),
    );

    doc.addPage(
      pw.Page(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: <pw.Widget>[
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: <pw.Widget>[
                      pw.Text(
                        'Wanderture',
                        style: const pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: ink),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text('Tax invoice', style: const pw.TextStyle(color: muted)),
                      pw.Text('GSTIN to be added', style: const pw.TextStyle(color: muted)),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: <pw.Widget>[
                    pw.Text(
                      inv.invoiceNumber,
                      style: const pw.TextStyle(fontWeight: pw.FontWeight.bold, color: ink),
                    ),
                    pw.Text('Issued ${inv.issuedAt.longDate}', style: const pw.TextStyle(color: muted)),
                    pw.Text('Booking ${b.code}', style: const pw.TextStyle(color: muted)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 28),
            pw.Text('Billed to', style: const pw.TextStyle(color: muted)),
            pw.Text(
              inv.customer.fullName,
              style: const pw.TextStyle(fontWeight: pw.FontWeight.bold, color: ink),
            ),
            if (inv.customer.email != null) pw.Text(inv.customer.email!, style: const pw.TextStyle(color: muted)),
            pw.Text('Place of supply: to be added', style: const pw.TextStyle(color: muted)),
            pw.SizedBox(height: 24),
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: line),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Text(
                    d.experience.title,
                    style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: ink),
                  ),
                  pw.Text('${d.slot.startsAt.dayTime} · Hosted by ${d.host.displayName}', style: const pw.TextStyle(color: muted)),
                  pw.SizedBox(height: 12),
                  row('${_inr(b.seatPricePaise)} x ${b.guests} guest${b.guests == 1 ? '' : 's'}${b.isDeal ? ' (deal price)' : ''}', _inr(b.subtotalPaise)),
                  if (b.promoDiscountPaise > 0) row('Promo ${d.promoCode ?? ''}'.trim(), '-${_inr(b.promoDiscountPaise)}'),
                  pw.Divider(color: line),
                  row('Total', _inr(b.totalPaise), bold: true),
                  if (b.creditsUsedPaise > 0) row('Paid with credits', _inr(b.creditsUsedPaise)),
                  row('HSN/SAC code', 'To be added'),
                  row('GST included', 'To be added'),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            if (d.refunds.isNotEmpty) ...<pw.Widget>[
              pw.Text(
                'Refunds',
                style: const pw.TextStyle(fontWeight: pw.FontWeight.bold, color: ink),
              ),
              for (final r in d.refunds) row('${r.createdAt.longDate} · ${r.reason}', '-${_inr(r.amountPaise + r.creditsReturnedPaise)}'),
            ],
            pw.Spacer(),
            pw.Text(
              'This is a computer-generated invoice. Wanderture acts as a marketplace; the experience is provided by the host named above.',
              style: const pw.TextStyle(color: muted, fontSize: 9),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Opens the system share sheet with the PDF.
  static Future<void> share(InvoiceVm inv) async {
    final bytes = await build(inv);
    await Printing.sharePdf(bytes: bytes, filename: '${inv.invoiceNumber}.pdf');
  }
}
