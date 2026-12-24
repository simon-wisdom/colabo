import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';

/// To be implemented with the backend team. The server must apply the voting
/// rules and calculate fees, totals and counts (see docs/API_CONTRACT.md).
class RemotePollRepository implements PollRepository {
  RemotePollRepository(this.client);

  final ApiClient client;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('The backend is not connected yet: ${invocation.memberName}');
  }
}
