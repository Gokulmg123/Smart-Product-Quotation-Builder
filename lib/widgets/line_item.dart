import 'package:flut_intern/models/line_itemmodel.dart';
import 'package:flutter/material.dart';
import '../models/line_itemmodel.dart';

class LineItemCard extends StatelessWidget {
  final LineItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LineItemCard({super.key, required this.item, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(item.productName),
        subtitle: Text(
            'Qty: ${item.quantity} × ${item.rate} | Disc: ${item.discount}% | Tax: ${item.tax}%\nTotal: ₹${item.total.toStringAsFixed(2)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}
