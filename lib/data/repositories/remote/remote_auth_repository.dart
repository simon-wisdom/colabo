import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/data/repositories/interfaces/auth_repository.dart';

/// To be implemented with the backend team. Every method uses [client] and the
/// paths agreed in docs/API_CONTRACT.md. Nothing is invented here.
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this.client);

  final ApiClient client;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('The backend is not connected yet: ${invocation.memberName}');
  }
}
