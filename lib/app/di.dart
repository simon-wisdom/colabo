import 'package:collabo/app/theme/theme_controller.dart';
import 'package:collabo/core/config/env.dart';
import 'package:collabo/core/network/api_client.dart';
import 'package:collabo/core/network/token_storage.dart';
import 'package:collabo/data/repositories/interfaces/auth_repository.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';
import 'package:collabo/data/repositories/mock/mock_auth_repository.dart';
import 'package:collabo/data/repositories/mock/mock_media_repository.dart';
import 'package:collabo/data/repositories/mock/mock_poll_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_repository.dart';
import 'package:collabo/data/repositories/mock/mock_user_store.dart';
import 'package:collabo/data/repositories/mock/mock_wallet_state.dart';
import 'package:collabo/data/repositories/remote/remote_auth_repository.dart';
import 'package:collabo/data/repositories/remote/remote_media_repository.dart';
import 'package:collabo/data/repositories/remote/remote_poll_repository.dart';
import 'package:collabo/data/repositories/remote/remote_user_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/data/services/notification_service.dart';
import 'package:collabo/data/services/storage_service.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';

/// Everything the app needs, created in one place. Mock or real repositories
/// are chosen by Env.useMock (--dart-define=USE_MOCK=false).
class AppDependencies {
  AppDependencies({
    required this.tokenStorage,
    required this.authRepository,
    required this.userRepository,
    required this.mediaRepository,
    required this.pollRepository,
    required this.imagePicker,
    required this.notificationService,
    required this.themeController,
    required this.auth,
  });

  factory AppDependencies.create() {
    final tokens = TokenStorage();
    final themeController = ThemeController();
    final notifications = StubNotificationService();
    late final AuthViewModel auth;

    final AuthRepository authRepository;
    final UserRepository userRepository;
    final MediaRepository mediaRepository;
    final PollRepository pollRepository;

    if (Env.useMock) {
      final store = MockUserStore(SecureKeyValueStorage());
      authRepository = MockAuthRepository(tokenStorage: tokens, store: store);
      userRepository = MockUserRepository(store: store);
      mediaRepository = MockMediaRepository();
      pollRepository = MockPollRepository(store: store, wallet: MockWalletState());
    } else {
      final client = ApiClient(
        baseUrl: Env.baseUrl,
        tokenStorage: tokens,
        onUnauthorized: () => auth.handleSessionExpired(),
      );
      authRepository = RemoteAuthRepository(client);
      userRepository = RemoteUserRepository(client);
      mediaRepository = RemoteMediaRepository(client);
      pollRepository = RemotePollRepository(client);
    }

    auth = AuthViewModel(repository: authRepository, notifications: notifications);
    return AppDependencies(
      tokenStorage: tokens,
      authRepository: authRepository,
      userRepository: userRepository,
      mediaRepository: mediaRepository,
      pollRepository: pollRepository,
      imagePicker: DeviceImagePickerService(),
      notificationService: notifications,
      themeController: themeController,
      auth: auth,
    );
  }

  final TokenStorage tokenStorage;
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final MediaRepository mediaRepository;
  final PollRepository pollRepository;
  final ImagePickerService imagePicker;
  final NotificationService notificationService;
  final ThemeController themeController;
  final AuthViewModel auth;

  void dispose() {
    auth.dispose();
    themeController.dispose();
  }
}
