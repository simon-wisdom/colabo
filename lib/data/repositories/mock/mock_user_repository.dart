import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';

/// Mock profile data. Only what finished sections use is implemented. The
/// rest (profiles, following, blocking, privacy) is added with its section.
class MockUserRepository implements UserRepository {
  MockUserRepository({
    required this.store,
    this.latency = const Duration(milliseconds: 500),
  });

  final MockUserStore store;
  final Duration latency;

  Future<void> _wait() {
    return latency == Duration.zero ? Future<void>.value() : Future<void>.delayed(latency);
  }

  Future<User> _current() async {
    final user = await store.currentUser();
    if (user == null) {
      throw const ApiException(
        type: ApiErrorType.unauthorized,
        message: 'Not signed in',
        statusCode: 401,
      );
    }
    return user;
  }

  @override
  Future<User> getMe() async {
    await _wait();
    return _current();
  }

  @override
  Future<User> updateMyProfile({
    String? displayName,
    String? username,
    String? bio,
    List<String>? interests,
    MediaFile? photo,
  }) async {
    await _wait();
    final current = await _current();
    final updated = current.copyWith(
      displayName: displayName,
      username: username,
      bio: bio,
      interests: interests,
      photo: photo,
    );
    await store.save(updated);
    return updated;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName} is built in a later section.');
  }
}
