import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendra_mobile/theme/app_theme.dart';
import 'package:vendra_mobile/widgets/logo.dart';

void main() {
  testWidgets('Vendra wordmark renders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: VendraWordmark())),
    );
    expect(find.text('Vendra'), findsOneWidget);
  });
}
