import 'package:collabo/app/app.dart';
import 'package:collabo/app/di.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

Future<void> _openPollsDev(WidgetTester tester, AppDependencies deps) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(ColabApp(dependencies: deps));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Profile'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open polls (dev)'));
  await tester.pumpAndSettle();
}

Future<void> _fillBasics(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Poll question'), 'Best snack?');
  await tester.enterText(find.widgetWithText(TextFormField, 'Answer 1'), 'Chips');
  await tester.enterText(find.widgetWithText(TextFormField, 'Answer 2'), 'Cake');
}

const _party = 'Where should we hold the end-of-semester party?';
const _talent = 'Who should win the campus talent competition?';

void main() {
  testWidgets('the dev screen lists group and space polls', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    expect(find.text(_party), findsOneWidget);
    expect(find.text(_talent), findsOneWidget);
    expect(find.text('Best jollof in town?'), findsOneWidget);
    expect(find.text('Which topics should we cover next?'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('voting on a free poll shows the new results', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text(_party));
    await tester.pumpAndSettle();
    expect(find.text('Pick an answer and vote.'), findsOneWidget);
    expect(find.text('60 votes'), findsOneWidget);

    await tester.tap(find.text('Beach resort'));
    await tester.pump();
    await tester.tap(find.text('Vote'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Vote recorded'), findsOneWidget);
    expect(find.text('61 votes'), findsOneWidget);
    expect(find.text('You have voted. Thank you!'), findsOneWidget);
    expect(find.text('Vote'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a closed poll shows results and no vote button', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text('Best jollof in town?'));
    await tester.pumpAndSettle();

    expect(find.text('This poll has closed.'), findsOneWidget);
    expect(find.text('Vote'), findsNothing);
    expect(find.text('Aunty Ngozi'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a paid vote is confirmed, paid and receipted', (tester) async {
    final wallet = MockWalletState();
    final deps = await buildSignedInDependencies(wallet: wallet);
    await _openPollsDev(tester, deps);

    await tester.tap(find.text(_talent));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ada on stage'));
    await tester.pump();
    await tester.tap(find.text('Continue to pay'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm your vote'), findsOneWidget);
    expect(find.text('₦110'), findsOneWidget);
    expect(wallet.balance.kobo, 500000);

    await tester.tap(find.text('Pay ₦110 and vote'));
    await tester.pumpAndSettle();

    expect(find.text('Vote confirmed'), findsOneWidget);
    expect(find.text('MOCKVOTE-1'), findsOneWidget);
    expect(find.text('Successful'), findsOneWidget);
    expect(wallet.balance.kobo, 489000);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('You have 4 votes left.'), findsOneWidget);
    expect(find.text('301 votes'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a low wallet balance blocks the vote and offers to fund', (tester) async {
    final wallet = MockWalletState(balance: const Money(100));
    final deps = await buildSignedInDependencies(wallet: wallet);
    await _openPollsDev(tester, deps);

    await tester.tap(find.text(_talent));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ada on stage'));
    await tester.pump();
    await tester.tap(find.text('Continue to pay'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay ₦110 and vote'));
    await tester.pumpAndSettle();

    expect(find.text('Your wallet balance is too low for this vote.'), findsOneWidget);
    expect(find.text('Vote confirmed'), findsNothing);
    expect(wallet.balance.kobo, 100);

    await tester.tap(find.text('Fund wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet is coming soon'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('creating a free group poll adds it to the list', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text('Create group poll'));
    await tester.pumpAndSettle();
    expect(find.text('Create poll'), findsOneWidget);

    await _fillBasics(tester);
    await tester.tap(find.text('Review and publish'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to publish?'), findsOneWidget);

    await tester.tap(find.text('Publish poll'));
    await tester.pumpAndSettle();

    expect(find.text('Polls (dev)'), findsOneWidget);
    expect(find.text('Best snack?'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a paid poll shows the fee summary before publishing', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text('Create group poll'));
    await tester.pumpAndSettle();
    await _fillBasics(tester);
    await tester.tap(find.text('Paid voting'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, 'Price per vote'), '200');
    await tester.tap(find.text('Review and publish'));
    await tester.pumpAndSettle();

    expect(find.text('Price per vote'), findsWidgets);
    expect(find.text('₦200'), findsOneWidget);
    expect(find.text('₦20'), findsOneWidget);
    expect(find.text('₦180'), findsOneWidget);

    await tester.tap(find.text('Publish poll'));
    await tester.pumpAndSettle();
    expect(find.text('Best snack?'), findsOneWidget);
    expect(find.text('Paid'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an incomplete poll shows what to fix and does not publish', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text('Create group poll'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review and publish'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ask a question'), findsOneWidget);
    expect(find.text('Add at least 2 options'), findsOneWidget);
    expect(find.text('Please fix the highlighted fields'), findsOneWidget);
    expect(find.text('Ready to publish?'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the creator can edit a poll that has no votes', (tester) async {
    final deps = await buildSignedInDependencies();
    await _openPollsDev(tester, deps);

    await tester.tap(find.text('Create group poll'));
    await tester.pumpAndSettle();
    await _fillBasics(tester);
    await tester.tap(find.text('Review and publish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish poll'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best snack?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit poll'));
    await tester.pumpAndSettle();
    expect(find.text('Edit poll'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Poll question'), 'Best drink?');
    await tester.tap(find.text('Review changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Best drink?'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
