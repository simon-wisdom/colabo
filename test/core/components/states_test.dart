import 'package:collabo/core/components/states/async_state_view.dart';
import 'package:collabo/core/components/states/empty_state.dart';
import 'package:collabo/core/components/states/error_state.dart';
import 'package:collabo/core/components/states/loading_state.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('LoadingState shows a progress indicator', (tester) async {
    await pumpApp(tester, const LoadingState(message: 'Loading groups'));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading groups'), findsOneWidget);
  });

  testWidgets('EmptyState shows its text and action', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      EmptyState(
        title: 'No groups yet',
        message: 'Join one to start chatting.',
        actionLabel: 'Discover groups',
        onAction: () => taps++,
      ),
    );

    expect(find.text('No groups yet'), findsOneWidget);
    expect(find.text('Join one to start chatting.'), findsOneWidget);
    await tester.tap(find.text('Discover groups'));
    expect(taps, 1);
  });

  testWidgets('ErrorState offers a retry', (tester) async {
    var retries = 0;
    await pumpApp(
      tester,
      ErrorState(message: 'No connection', onRetry: () => retries++),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  group('AsyncStateView', () {
    Widget view(AsyncState<List<String>> state) {
      return AsyncStateView<List<String>>(
        state: state,
        onRetry: () {},
        builder: (context, items) => Text('items: ${items.length}'),
      );
    }

    testWidgets('shows loading', (tester) async {
      await pumpApp(tester, view(const AsyncState<List<String>>.loading()));
      expect(find.byType(LoadingState), findsOneWidget);
    });

    testWidgets('shows empty', (tester) async {
      await pumpApp(tester, view(const AsyncState<List<String>>.empty()));
      expect(find.byType(EmptyState), findsOneWidget);
    });

    testWidgets('shows error', (tester) async {
      await pumpApp(tester, view(const AsyncState<List<String>>.failure('Oops')));
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('Oops'), findsOneWidget);
    });

    testWidgets('shows data', (tester) async {
      await pumpApp(
        tester,
        view(const AsyncState<List<String>>.data(<String>['a', 'b'])),
      );
      expect(find.text('items: 2'), findsOneWidget);
    });
  });
}
