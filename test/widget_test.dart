import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:wattiq/app.dart';
import 'package:wattiq/providers/report_provider.dart';

void main() {
  testWidgets('Wattiq app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ReportProvider(),
        child: const WattiqApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}