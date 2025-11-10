import 'dart:typed_data';
import 'package:flut_intern/models/currency.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/line_itemmodel.dart';

Future<Uint8List> generateQuotePdf({
  required String clientName,
  required String clientAddress,
  required String reference,
   required String currency,
  required List<LineItem> items,
}) async {
  final pdf = pw.Document();
 final currencySymbol = CurrencyService.getCurrencySymbol(currency);
  
  double subtotal = 0, totalDiscount = 0, totalTax = 0;
  for (var i in items) {
    final base = i.quantity * i.rate;
    final discount = base * (i.discount / 100);
    final tax = (base - discount) * (i.tax / 100);
    subtotal += base;
    totalDiscount += discount;
    totalTax += tax;
  }
  final total = subtotal - totalDiscount + totalTax;

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('QUOTE', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 16),
            pw.Text('Name: $clientName'),
            pw.Text('Address: $clientAddress'),
            pw.Text('Reference: $reference'),
            pw.SizedBox(height: 20),
            // ignore: deprecated_member_use
            pw.Table.fromTextArray(
              headers: ['Product', 'Qty', 'Rate', 'Discount %', 'Tax %', 'Total'],
              data: items.map((i) {
                i.calculateTotal();
                return [
                  i.productName,
                  i.quantity.toString(),
                  i.rate.toStringAsFixed(2),
                  i.discount.toStringAsFixed(2),
                  i.tax.toStringAsFixed(2),
                  i.total.toStringAsFixed(2),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellAlignment: pw.Alignment.centerLeft,
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              cellHeight: 25,
            ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                 pw.Text('Subtotal: $currencySymbol${subtotal.toStringAsFixed(2)}'),
pw.Text('Discount: $currencySymbol${totalDiscount.toStringAsFixed(2)}'),
pw.Text('Tax: $currencySymbol${totalTax.toStringAsFixed(2)}'),
pw.Text('Total: $currencySymbol${total.toStringAsFixed(2)}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                ],
              ),
            )
          ],
        );
      },
    ),
  );

  return pdf.save();
}
