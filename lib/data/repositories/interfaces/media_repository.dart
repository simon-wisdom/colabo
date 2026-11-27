import 'package:collabo/core/models/media_file.dart';

/// Uploads. A picked file is not uploaded until this returns a MediaFile with a url.
///
/// Implementations throw ApiException (section B) on failure.
abstract class MediaRepository {
  /// Uploads a local file and returns the server MediaFile.
  Future<MediaFile> upload(MediaFile local);
}
