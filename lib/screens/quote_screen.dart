import 'package:flut_intern/models/currency.dart';
import 'package:flut_intern/screens/preview_screen.dart';
import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../models/line_itemmodel.dart';
import '../widgets/clinet_info.dart';
import '../widgets/quote_summary.dart';
import '../widgets/custome_text_field.dart';

class QuoteFormScreen extends StatefulWidget {
  const QuoteFormScreen({super.key});

  @override
  State<QuoteFormScreen> createState() => _QuoteFormScreenState();
}

class _QuoteFormScreenState extends State<QuoteFormScreen> {
  Client client = Client();
  List<LineItem> items = [LineItem()];
  String selectedCurrency = 'INR';

  List<TextEditingController> productControllers = [];
  List<TextEditingController> qtyControllers = [];
  List<TextEditingController> rateControllers = [];
  List<TextEditingController> discountControllers = [];
  List<TextEditingController> taxControllers = [];
  List<bool> taxInclusiveFlags = [];

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    productControllers = [TextEditingController()];
    qtyControllers = [TextEditingController()];
    rateControllers = [TextEditingController()];
    discountControllers = [TextEditingController()];
    taxControllers = [TextEditingController()];
    taxInclusiveFlags = [false];
  }

  void _changeCurrency(String? newCurrency) {
  if (newCurrency != null && newCurrency != selectedCurrency) {
    setState(() {
      
      for (int i = 0; i < items.length; i++) {
     
        double newRate = CurrencyService.convertAmount(
          items[i].rate, 
          selectedCurrency, 
          newCurrency
        );
        
        
        items[i] = items[i].copyWith(rate: newRate);
        
       
        rateControllers[i].text = newRate.toStringAsFixed(2);
        
      
        if (items[i].baseAmount != null && items[i].baseAmount! > 0) {
          double newBaseAmount = CurrencyService.convertAmount(
            items[i].baseAmount!, 
            selectedCurrency, 
            newCurrency
          );
          items[i] = items[i].copyWith(baseAmount: newBaseAmount);
        }
        
    
        items[i].calculateTotal();
      }
      
      selectedCurrency = newCurrency;
    });
  }
}

  void _addRow() {
    setState(() {
      items.add(LineItem());
      productControllers.add(TextEditingController());
      qtyControllers.add(TextEditingController());
      rateControllers.add(TextEditingController());
      discountControllers.add(TextEditingController());
      taxControllers.add(TextEditingController());
      taxInclusiveFlags.add(false);
    });
  }

  void _removeRow(int index) {
    setState(() {
      if (items.length > 1) {
        items.removeAt(index);
        productControllers.removeAt(index).dispose();
        qtyControllers.removeAt(index).dispose();
        rateControllers.removeAt(index).dispose();
        discountControllers.removeAt(index).dispose();
        taxControllers.removeAt(index).dispose();
        taxInclusiveFlags.removeAt(index);
      } else {
        items[index] = LineItem();
        productControllers[index].clear();
        qtyControllers[index].clear();
        rateControllers[index].clear();
        discountControllers[index].clear();
        taxControllers[index].clear();
        taxInclusiveFlags[index] = false;
      }
    });
  }

  void _updateProductName(int index, String value) {
    setState(() {
      items[index].productName = value;
      items[index].calculateTotal();
    });
  }

  void _updateQuantity(int index, String value) {
    setState(() {
      items[index].quantity = int.tryParse(value) ?? 1;
      _handleTaxInclusiveCalculation(index);
      items[index].calculateTotal();
    });
  }

  void _updateRate(int index, String value) {
    setState(() {
      items[index].rate = double.tryParse(value) ?? 0;
      _handleTaxInclusiveCalculation(index);
      items[index].calculateTotal();
    });
  }

  void _updateDiscount(int index, String value) {
    setState(() {
      items[index].discount = double.tryParse(value) ?? 0;
      _handleTaxInclusiveCalculation(index);
      items[index].calculateTotal();
    });
  }

  void _updateTax(int index, String value) {
    setState(() {
      items[index].tax = double.tryParse(value) ?? 0;
      _handleTaxInclusiveCalculation(index);
      items[index].calculateTotal();
    });
  }

  void _handleTaxInclusiveCalculation(int index) {
    if (taxInclusiveFlags[index] && items[index].rate > 0 && items[index].tax > 0) {
      double taxRate = items[index].tax;
      double inclusiveAmount = items[index].rate;
      double baseAmount = inclusiveAmount / (1 + taxRate / 100);
      items[index].baseAmount = baseAmount;
    } else {
      items[index].baseAmount = items[index].rate;
    }
  }

  void _toggleTaxInclusive(int index, bool? value) {
    setState(() {
      taxInclusiveFlags[index] = value ?? false;
      _handleTaxInclusiveCalculation(index);
      items[index].calculateTotal();
    });
  }

  @override
  void dispose() {
    for (var controller in productControllers) {
      controller.dispose();
    }
    for (var controller in qtyControllers) {
      controller.dispose();
    }
    for (var controller in rateControllers) {
      controller.dispose();
    }
    for (var controller in discountControllers) {
      controller.dispose();
    }
    for (var controller in taxControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote Form'),
        backgroundColor: Colors.grey.shade100,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: selectedCurrency,
              underline: Container(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              dropdownColor: Colors.white,
              items: const [
                DropdownMenuItem(
                  value: 'INR',
                  child: Row(
                    children: [
                      Text('₹'),
                      SizedBox(width: 4),
                      Text('INR'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'USD',
                  child: Row(
                    children: [
                      Text('\$'),
                      SizedBox(width: 4),
                      Text('USD'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'EUR',
                  child: Row(
                    children: [
                      Text('€'),
                      SizedBox(width: 4),
                      Text('EUR'),
                    ],
                  ),
                ),
                
              ],
              onChanged: _changeCurrency,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClientInfoForm(
              client: client,
              onChanged: (updated) => setState(() => client = updated),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Items',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return Card(
                  key: ValueKey('item_$index'),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: productControllers[index],
                          label: 'Product/Service Name',
                          onChanged: (v) => _updateProductName(index, v),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: qtyControllers[index],
                                label: 'Qty',
                                type: TextInputType.number,
                                onChanged: (v) => _updateQuantity(index, v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomTextField(

                                controller: rateControllers[index],
                                label: taxInclusiveFlags[index] 
                                    ? 'Rate (Incl. Tax)' 
                                    : 'Rate',
                                type: TextInputType.number,
                               
                                onChanged: (v) => _updateRate(index, v),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: discountControllers[index],
                                label: 'Discount %',
                                type: TextInputType.number,
                                onChanged: (v) => _updateDiscount(index, v),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 140,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 40,
                                    child: Checkbox(
                                      value: taxInclusiveFlags[index],
                                      onChanged: (value) => _toggleTaxInclusive(index, value),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'Tax\nIncl.',
                                    style: TextStyle(fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: CustomTextField(
                                      controller: taxControllers[index],
                                      label: 'Tax %',
                                      type: TextInputType.number,
                                      onChanged: (v) => _updateTax(index, v),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (taxInclusiveFlags[index] && items[index].rate > 0 && items[index].tax > 0)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Base Amount: ${CurrencyService.getCurrencySymbol(selectedCurrency)}${items[index].baseAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Total: ${CurrencyService.getCurrencySymbol(selectedCurrency)}${items[index].total.toStringAsFixed(2)}',
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeRow(index),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              onPressed: _addRow,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add New Row',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            QuoteSummary(items: items, currency: selectedCurrency),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                elevation: 3,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuotePreviewScreen(
                      client: client, 
                      items: items,
                      currency: selectedCurrency,
                    ),
                  ),
                );
              },
              child: const Text(
                'Preview Quote',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}