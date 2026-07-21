// Basic smoke test: the app boots and shows the splash screen without
// throwing, then a frame settles.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aquaflow_customer/main.dart';

void main() {
  testWidgets('App boots and shows the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const AquaFlowCustomerApp());

    // Splash screen branding should be visible immediately.
    expect(find.text('AquaFlow'), findsOneWidget);
    expect(find.text('Customer App'), findsOneWidget);
    expect(find.byIcon(Icons.water), findsOneWidget);
  });
}
