import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/components/inputs/otp_input.dart';
import 'package:collabo/core/components/inputs/search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('AppTextField shows its label and reports changes', (tester) async {
    String? changed;
    await pumpApp(
      tester,
      AppTextField(label: 'Display name', onChanged: (value) => changed = value),
    );

    expect(find.text('Display name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Simon');
    expect(changed, 'Simon');
  });

  testWidgets('AppTextField shows a validator error inside a Form', (tester) async {
    final formKey = GlobalKey<FormState>();
    await pumpApp(
      tester,
      Form(
        key: formKey,
        child: AppTextField(
          label: 'Username',
          validator: (value) =>
              (value == null || value.isEmpty) ? 'Required' : null,
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('SearchField shows a clear button and clears', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpApp(tester, SearchField(controller: controller));

    expect(find.byTooltip('Clear'), findsNothing);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.byTooltip('Clear'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();
    expect(controller.text, isEmpty);
  });

  testWidgets('OtpInput reports completion when all digits are entered',
      (tester) async {
    String? completed;
    await pumpApp(
      tester,
      OtpInput(autofocus: false, onCompleted: (code) => completed = code),
    );

    await tester.enterText(find.byType(TextField), '12345');
    expect(completed, isNull);
    await tester.enterText(find.byType(TextField), '123456');
    expect(completed, '123456');
  });
}
