import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_app01/main.dart';
import 'package:flutter_app01/providers/portfolio_provider.dart';

void main() {
  testWidgets('App main smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PortfolioProvider()),
        ],
        child: const PortfolioApp(),
      ),
    );

    expect(find.text('My Portfolio'), findsOneWidget);
  });
}
