import 'package:flut_intern/screens/quote_screen.dart';
import 'package:flutter/material.dart';
import 'screens/quote_screen.dart';

void main() {
  runApp(const QuoteApp());
}

class QuoteApp extends StatelessWidget {
  const QuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quote Form',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const QuoteFormScreen(),
    );
  }
}
