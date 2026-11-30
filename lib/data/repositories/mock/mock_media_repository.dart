import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';

/// Mock upload: pretends the file was uploaded and returns a fake url.
/// The local path is kept so the picture still shows in this session.
class MockMediaRepository implements MediaRepository {
  MockMediaRepository({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;

  @override
  Future<MediaFile> upload(MediaFile local) async {
    if (latency != Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return local.copyWith(
      url: 'https://mock.colabo.app/uploads/${local.name ?? 'file'}',
    );
  }
}
