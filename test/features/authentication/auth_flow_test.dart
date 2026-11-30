import 'package:collabo/app/app.dart';
import 'package:collabo/app/di.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

Future<void> _pumpApp(WidgetTester tester, AppDependencies deps) async {
  await tester.pumpWidget(ColabApp(dependencies: deps));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sign up from Welcome to Home', (tester) async {
    await _pumpApp(tester, buildTestDependencies());

    expect(find.text('Create account'), findsOneWidget);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '08012345678');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    expect(find.text('Choose a username'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'newuser');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('Username is available'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Set up your profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Simon');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Stay in the loop'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('Home is coming soon'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a returning user stays logged in and can log out', (tester) async {
    final deps = buildTestDependencies();
    const phone = '+2348012345678';
    await deps.authRepository.requestOtp(phoneNumber: phone, isSignUp: true);
    await deps.authRepository.verifyOtp(phoneNumber: phone, code: '123456');
    await deps.authRepository.setUsername('simon_o');
    await deps.userRepository.updateMyProfile(displayName: 'Simon');

    await _pumpApp(tester, deps);
    expect(find.text('Home is coming soon'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile is coming soon'), findsOneWidget);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('logging in with an unknown number shows a message', (tester) async {
    await _pumpApp(tester, buildTestDependencies());

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '08012345678');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('No account found for this number. Sign up first.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a wrong code shows an error and stays on the code screen', (tester) async {
    await _pumpApp(tester, buildTestDependencies());

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '08012345678');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('That code is not correct. Try again.'), findsOneWidget);
    expect(find.text('Enter the code'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a guarded screen sends a logged-out user to Welcome', (tester) async {
    await _pumpApp(tester, buildTestDependencies());

    expect(find.text('Home is coming soon'), findsNothing);
    expect(find.text('Create account'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
