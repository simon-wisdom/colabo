import 'package:collabo/core/models/media_file.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

enum ImagePickSource { camera, gallery }

enum ImagePickProblem { permissionDenied, unsupportedFile, failed }

class ImagePickException implements Exception {
  const ImagePickException(this.problem);

  final ImagePickProblem problem;

  String get message {
    return switch (problem) {
      ImagePickProblem.permissionDenied =>
        'Colabo needs permission to use your camera or photos. You can allow it in your phone settings.',
      ImagePickProblem.unsupportedFile =>
        'That file type is not supported. Choose a JPG, PNG or WebP picture.',
      ImagePickProblem.failed => 'Could not get that picture. Please try again.',
    };
  }
}

/// Picks a picture from the camera or gallery. The result is a local preview.
/// It is NOT uploaded until the backend returns a url.
abstract class ImagePickerService {
  /// Returns null when the user cancels. Throws [ImagePickException] when
  /// permission is denied, the file type is not supported or picking fails.
  Future<MediaFile?> pick(ImagePickSource source);
}

class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  static const Set<String> _allowed = <String>{'jpg', 'jpeg', 'png', 'webp', 'heic'};

  final ImagePicker _picker;

  @override
  Future<MediaFile?> pick(ImagePickSource source) async {
    try {
      // maxWidth, maxHeight and imageQuality resize and compress before upload.
      final file = await _picker.pickImage(
        source: source == ImagePickSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file == null) return null;
      final dot = file.name.lastIndexOf('.');
      final extension = dot < 0 ? '' : file.name.substring(dot + 1).toLowerCase();
      if (!_allowed.contains(extension)) {
        throw const ImagePickException(ImagePickProblem.unsupportedFile);
      }
      return MediaFile(
        localPath: file.path,
        name: file.name,
        mimeType: extension == 'jpg' ? 'image/jpeg' : 'image/$extension',
        sizeBytes: await file.length(),
      );
    } on PlatformException catch (error) {
      if (error.code.contains('denied')) {
        throw const ImagePickException(ImagePickProblem.permissionDenied);
      }
      throw const ImagePickException(ImagePickProblem.failed);
    }
  }
}
