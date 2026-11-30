import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';

/// To be implemented with the backend team.
class RemoteUserRepository implements UserRepository {
  RemoteUserRepository(this.client);

  final ApiClient client;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('The backend is not connected yet: ${invocation.memberName}');
  }
}
