import 'package:collabo/core/components/feedback/app_bottom_sheet.dart';
import 'package:collabo/core/components/feedback/app_dialog.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/media/image_picker_sheet.dart';
import 'package:collabo/core/components/media/image_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Widget _launcher(void Function(BuildContext context) onTap) {
  return Builder(
    builder: (context) => TextButton(
      onPressed: () => onTap(context),
      child: const Text('open'),
    ),
  );
}

void main() {
  testWidgets('ImagePreview shows an empty box and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(tester, ImagePreview(onTapEmpty: () => taps++));

    expect(find.text('Add a photo'), findsOneWidget);
    await tester.tap(find.text('Add a photo'));
    expect(taps, 1);
  });

  testWidgets('showConfirmDialog returns true when confirmed', (tester) async {
    bool? result;
    await pumpApp(
      tester,
      _launcher((context) async {
        result = await showConfirmDialog(
          context,
          title: 'Delete group?',
          confirmLabel: 'Delete',
          isDestructive: true,
        );
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Delete group?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('showConfirmDialog returns false when cancelled', (tester) async {
    bool? result;
    await pumpApp(
      tester,
      _launcher((context) async {
        result = await showConfirmDialog(context, title: 'Leave group?');
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('showAppBottomSheet shows a title and content', (tester) async {
    await pumpApp(
      tester,
      _launcher((context) {
        showAppBottomSheet<void>(
          context,
          title: 'Options',
          builder: (_) => const Text('Sheet body'),
        );
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Options'), findsOneWidget);
    expect(find.text('Sheet body'), findsOneWidget);
  });

  testWidgets('showImagePickerSheet returns the choice', (tester) async {
    ImagePickChoice? choice;
    await pumpApp(
      tester,
      _launcher((context) async {
        choice = await showImagePickerSheet(context, allowRemove: true);
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Remove photo'), findsOneWidget);
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    expect(choice, ImagePickChoice.gallery);
  });

  testWidgets('showImagePickerSheet hides remove by default', (tester) async {
    await pumpApp(
      tester,
      _launcher((context) {
        showImagePickerSheet(context);
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('AppSnackbar shows a message', (tester) async {
    await pumpApp(
      tester,
      _launcher((context) => AppSnackbar.success(context, 'Saved')),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
  });
}
