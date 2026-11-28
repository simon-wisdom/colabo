import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('PrimaryButton shows its label and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(tester, PrimaryButton(label: 'Continue', onPressed: () => taps++));

    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    expect(taps, 1);
  });

  testWidgets('PrimaryButton ignores taps while loading', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      PrimaryButton(label: 'Continue', isLoading: true, onPressed: () => taps++),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('PrimaryButton ignores taps when disabled', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      PrimaryButton(label: 'Continue', isDisabled: true, onPressed: () => taps++),
    );

    await tester.tap(find.text('Continue'), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('SecondaryButton handles taps', (tester) async {
    var taps = 0;
    await pumpApp(tester, SecondaryButton(label: 'Skip', onPressed: () => taps++));

    await tester.tap(find.text('Skip'));
    expect(taps, 1);
  });

  testWidgets('IconActionButton has a tooltip and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      IconActionButton(
        icon: Icons.add,
        tooltip: 'Add',
        onPressed: () => taps++,
      ),
    );

    expect(find.byTooltip('Add'), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    expect(taps, 1);
  });
}
