import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:t20/app/theme.dart';
import 'package:t20/core/utils/format.dart';
import 'package:t20/core/widgets/buttons.dart';

void main() {
  testWidgets('GradientButton renders label and fires onPressed',
      (WidgetTester tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: Scaffold(
          body: GradientButton(label: 'Sign in', onPressed: () => tapped = true),
        ),
      ),
    );

    expect(find.text('Sign in'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    expect(tapped, isTrue);
  });

  test('formatMoney formats TZS amounts', () {
    expect(formatMoney(1245000), 'TZS 1,245,000');
    expect(formatMoney(0), 'TZS 0');
    expect(formatMoney(null), 'TZS 0');
  });
}
