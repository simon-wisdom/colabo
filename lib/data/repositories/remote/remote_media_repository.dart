import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';

/// To be implemented with the backend team (multipart upload through [client]).
class RemoteMediaRepository implements MediaRepository {
  RemoteMediaRepository(this.client);

  final ApiClient client;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('The backend is not connected yet: ${invocation.memberName}');
  }
}
