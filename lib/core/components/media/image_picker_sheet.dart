import 'package:collabo/core/components/feedback/app_bottom_sheet.dart';
import 'package:flutter/material.dart';

enum ImagePickChoice { camera, gallery, remove }

/// Asks how to add a photo. It only returns the choice. The picking itself is
/// done by the image picker service.
Future<ImagePickChoice?> showImagePickerSheet(
  BuildContext context, {
  bool allowRemove = false,
}) {
  return showAppBottomSheet<ImagePickChoice>(
    context,
    title: 'Add a photo',
    builder: (sheetContext) {
      final errorColor = Theme.of(sheetContext).colorScheme.error;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.of(sheetContext).pop(ImagePickChoice.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.of(sheetContext).pop(ImagePickChoice.gallery),
          ),
          if (allowRemove)
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: errorColor),
              title: Text('Remove photo', style: TextStyle(color: errorColor)),
              onTap: () => Navigator.of(sheetContext).pop(ImagePickChoice.remove),
            ),
        ],
      );
    },
  );
}
