import 'package:collabo/core/components/chips/interest_chip.dart';
import 'package:collabo/core/components/layout/settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('InterestChip shows its label', (tester) async {
    await pumpApp(tester, const InterestChip(label: 'Music'));
    expect(find.text('Music'), findsOneWidget);
  });

  testWidgets('InterestChip reports selection', (tester) async {
    bool? selected;
    await pumpApp(
      tester,
      InterestChip(label: 'Music', onSelected: (value) => selected = value),
    );

    await tester.tap(find.text('Music'));
    expect(selected, isTrue);
  });

  testWidgets('SettingsTile.navigation shows an arrow and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      SettingsTile.navigation(
        title: 'Privacy',
        subtitle: 'Who can find you',
        icon: Icons.lock_outline,
        onTap: () => taps++,
      ),
    );

    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Who can find you'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('Privacy'));
    expect(taps, 1);
  });

  testWidgets('SettingsTile.toggle flips when the row is tapped', (tester) async {
    bool? latest;
    await pumpApp(
      tester,
      SettingsTile.toggle(
        title: 'Streaks',
        value: false,
        onChanged: (value) => latest = value,
      ),
    );

    await tester.tap(find.text('Streaks'));
    expect(latest, isTrue);
    await tester.tap(find.byType(Switch));
    expect(latest, isTrue);
  });
}
