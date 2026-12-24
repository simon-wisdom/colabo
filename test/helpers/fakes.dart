import 'dart:convert';
import 'dart:io';

import 'package:collabo/app/di.dart';
import 'package:collabo/app/theme/theme_controller.dart';
import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/core/network/token_storage.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/repositories/mock/mock_auth_repository.dart';
import 'package:collabo/data/repositories/mock/mock_media_repository.dart';
import 'package:collabo/data/repositories/mock/mock_poll_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/data/services/notification_service.dart';
import 'package:collabo/data/services/storage_service.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';

class FakeTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<void> clear() async => token = null;

  @override
  Future<bool> hasSession() async => token != null && token!.isNotEmpty;

  @override
  Future<String?> readAccessToken() async => token;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    token = accessToken;
  }
}

class FakeImagePickerService implements ImagePickerService {
  MediaFile? result;
  ImagePickException? error;

  @override
  Future<MediaFile?> pick(ImagePickSource source) async {
    if (error != null) throw error!;
    return result;
  }
}

/// The mock polls, read from the real asset file so it is tested too.
Future<List<Poll>> seedPollsFromFile() async {
  final raw = File('assets/mock_data/polls.json').readAsStringSync();
  return (jsonDecode(raw) as List<dynamic>)
      .map((json) => Poll.fromJson(json as Map<String, dynamic>))
      .toList();
}

/// Mock repositories with no delay, so tests run fast.
AppDependencies buildTestDependencies({
  InMemoryKeyValueStorage? storage,
  FakeTokenStorage? tokens,
  FakeImagePickerService? imagePicker,
  MockWalletState? wallet,
  DateTime Function()? clock,
}) {
  final tokenStorage = tokens ?? FakeTokenStorage();
  final store = MockUserStore(storage ?? InMemoryKeyValueStorage());
  final authRepository = MockAuthRepository(
    tokenStorage: tokenStorage,
    store: store,
    latency: Duration.zero,
    clock: () => DateTime(2026, 1, 1),
  );
  final notifications = StubNotificationService();
  return AppDependencies(
    tokenStorage: tokenStorage,
    authRepository: authRepository,
    userRepository: MockUserRepository(store: store, latency: Duration.zero),
    mediaRepository: MockMediaRepository(latency: Duration.zero),
    pollRepository: MockPollRepository(
      store: store,
      wallet: wallet ?? MockWalletState(),
      loadSeed: seedPollsFromFile,
      latency: Duration.zero,
      clock: clock,
    ),
    imagePicker: imagePicker ?? FakeImagePickerService(),
    notificationService: notifications,
    themeController: ThemeController(),
    auth: AuthViewModel(repository: authRepository, notifications: notifications),
  );
}

/// Dependencies with a finished account already signed in.
Future<AppDependencies> buildSignedInDependencies({
  FakeImagePickerService? imagePicker,
  MockWalletState? wallet,
  DateTime Function()? clock,
}) async {
  final deps = buildTestDependencies(imagePicker: imagePicker, wallet: wallet, clock: clock);
  const phone = '+2348012345678';
  await deps.authRepository.requestOtp(phoneNumber: phone, isSignUp: true);
  await deps.authRepository.verifyOtp(phoneNumber: phone, code: '123456');
  await deps.authRepository.setUsername('simon_o');
  await deps.userRepository.updateMyProfile(displayName: 'Simon');
  return deps;
}
