
import 'package:flut_intern/models/currency.dart';
import 'package:flutter/material.dart';
import '../models/line_itemmodel.dart';

class QuoteSummary extends StatelessWidget {
  final List<LineItem> items;
  final String currency;

  const QuoteSummary({
    super.key, 
    required this.items,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    double subtotal = 0;
    double totalDiscount = 0;
    double totalTax = 0;

    for (var item in items) {

      final displayRate = item.baseAmount ?? item.rate;
      final base = item.quantity * displayRate;
      final discountAmount = base * (item.discount / 100);
      final taxAmount = (base - discountAmount) * (item.tax / 100);

      subtotal += base;
      totalDiscount += discountAmount;
      totalTax += taxAmount;
    }

    final grandTotal = subtotal - totalDiscount + totalTax;
    final currencySymbol = CurrencyService.getCurrencySymbol(currency);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Subtotal: $currencySymbol${subtotal.toStringAsFixed(2)}'),
        Text('Discount: $currencySymbol${totalDiscount.toStringAsFixed(2)}'),
        Text('Tax: $currencySymbol${totalTax.toStringAsFixed(2)}'),
        const Divider(),
        Text(
          'Total: $currencySymbol${grandTotal.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ],
    );
  }
}