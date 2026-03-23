import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roommates/main.dart';

void main() {
  testWidgets('RoommatesApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RoommatesApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
