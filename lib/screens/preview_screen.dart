import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../models/line_itemmodel.dart';
import 'package:printing/printing.dart';
import '../widgets/quote_pdf.dart';

class QuotePreviewScreen extends StatelessWidget {
  final Client client;
  final List<LineItem> items;

  const QuotePreviewScreen({
    super.key,
    required this.client,
    required this.items, required String currency,
  });

  @override
  Widget build(BuildContext context) {
    double subtotal = 0;
    double totalDiscount = 0;
    double totalTax = 0;

    for (var item in items) {
      final base = item.quantity * item.rate;
      final discountAmount = base * (item.discount / 100);
      final taxAmount = (base - discountAmount) * (item.tax / 100);

      subtotal += base;
      totalDiscount += discountAmount;
      totalTax += taxAmount;
    }

    final grandTotal = subtotal - totalDiscount + totalTax;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Client Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Name: ${client.name.isEmpty ? "-" : client.name}'),
              Text('Address: ${client.address.isEmpty ? "-" : client.address}'),
              Text('Reference: ${client.reference.isEmpty ? "-" : client.reference}'),
              const SizedBox(height: 20),

              const Text(
                'Quote Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Table(
                border: TableBorder.all(color: Colors.black26),
                columnWidths: const {
                  0: FlexColumnWidth(3),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(1.5),
                  3: FlexColumnWidth(1.5),
                  4: FlexColumnWidth(1.5),
                  5: FlexColumnWidth(2),
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFE0E0E0)),
                    children: [
                      _cell('Product'),
                      _cell('Qty'),
                      _cell('Rate'),
                      _cell('Disc %'),
                      _cell('Tax %'),
                      _cell('Total'),
                    ],
                  ),
                  for (var item in items)
                    TableRow(children: [
                      _cell(item.productName),
                      _cell(item.quantity.toString()),
                      _cell(item.rate.toStringAsFixed(2)),
                      _cell(item.discount.toStringAsFixed(2)),
                      _cell(item.tax.toStringAsFixed(2)),
                      _cell(item.total.toStringAsFixed(2)),
                    ]),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(thickness: 1.2),

              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Subtotal: ₹${subtotal.toStringAsFixed(2)}'),
                    Text('Discount: ₹${totalDiscount.toStringAsFixed(2)}'),
                    Text('Tax: ₹${totalTax.toStringAsFixed(2)}'),
                    const Divider(),
                    Text(
                      'Grand Total: ₹${grandTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)
                    )
                  ),
                  icon: const Icon(Icons.picture_as_pdf,color: Colors.white,),
                  label: const Text('Download PDF',style: TextStyle(color: Colors.white),),
                  onPressed: () async {
                    final pdfData = await generateQuotePdf(
                      clientName: client.name,
                      clientAddress: client.address,
                      reference: client.reference,
                      items: items, currency: '',
                    );
                    await Printing.layoutPdf(onLayout: (format) async => pdfData);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text.isEmpty ? '-' : text,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}
