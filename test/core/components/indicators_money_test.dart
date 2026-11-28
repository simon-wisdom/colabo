import 'package:collabo/core/components/indicators/countdown_timer.dart';
import 'package:collabo/core/components/indicators/notification_badge.dart';
import 'package:collabo/core/components/indicators/progress_bar.dart';
import 'package:collabo/core/components/indicators/streak_indicator.dart';
import 'package:collabo/core/components/money/fee_summary.dart';
import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/core/components/money/test_mode_badge.dart';
import 'package:collabo/core/models/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('StreakIndicator shows the count', (tester) async {
    await pumpApp(tester, const StreakIndicator(count: 7));
    expect(find.text('7'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
  });

  testWidgets('NotificationBadge shows a count, caps at 99+, hides at zero', (tester) async {
    await pumpApp(
      tester,
      const NotificationBadge(count: 5, child: Icon(Icons.notifications_outlined)),
    );
    expect(find.text('5'), findsOneWidget);

    await pumpApp(
      tester,
      const NotificationBadge(count: 150, child: Icon(Icons.notifications_outlined)),
    );
    expect(find.text('99+'), findsOneWidget);

    await pumpApp(
      tester,
      const NotificationBadge(count: 0, child: Icon(Icons.notifications_outlined)),
    );
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets('AppProgressBar clamps its value and shows labels', (tester) async {
    await pumpApp(
      tester,
      const AppProgressBar(value: 1.5, label: 'Raised', valueLabel: '100%'),
    );

    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, 1.0);
    expect(find.text('Raised'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('CountdownTimer ticks and finishes', (tester) async {
    var now = DateTime(2026, 1, 1, 12);
    final target = now.add(const Duration(seconds: 90));
    var finished = 0;
    await pumpApp(
      tester,
      CountdownTimer(target: target, clock: () => now, onFinished: () => finished++),
    );

    expect(find.text('01m 30s'), findsOneWidget);
    now = now.add(const Duration(seconds: 60));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('30s'), findsOneWidget);
    now = now.add(const Duration(seconds: 40));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Started'), findsOneWidget);
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('MoneyText formats naira', (tester) async {
    await pumpApp(tester, const MoneyText(Money(150050)));
    expect(find.text('₦1,500.50'), findsOneWidget);

    await pumpApp(tester, const MoneyText(Money(10000), showPlus: true));
    expect(find.text('+₦100'), findsOneWidget);
  });

  testWidgets('FeeSummary shows price, fee and total as given', (tester) async {
    await pumpApp(
      tester,
      const FeeSummary(
        price: Money(10000),
        fee: Money(1000),
        total: Money(11000),
        quantity: 1,
      ),
    );

    expect(find.text('Price x1'), findsOneWidget);
    expect(find.text('₦100'), findsOneWidget);
    expect(find.text('Colabo fee'), findsOneWidget);
    expect(find.text('₦10'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('₦110'), findsOneWidget);
  });

  testWidgets('TestModeBadge follows its visible flag', (tester) async {
    await pumpApp(tester, const TestModeBadge(visible: true));
    expect(find.text('Test mode'), findsOneWidget);

    await pumpApp(tester, const TestModeBadge(visible: false));
    expect(find.text('Test mode'), findsNothing);
  });
}
