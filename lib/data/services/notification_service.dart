/// Asks for notification permission. This is a stand-in until push
/// notifications are connected with the backend. Then a real implementation
/// (for example with a permission or Firebase Messaging package) replaces it.
abstract class NotificationService {
  Future<bool> isPermissionGranted();
  Future<bool> requestPermission();
}

/// Pretends the permission was granted. Nothing is shown to the system.
class StubNotificationService implements NotificationService {
  bool _granted = false;

  @override
  Future<bool> isPermissionGranted() async => _granted;

  @override
  Future<bool> requestPermission() async {
    _granted = true;
    return _granted;
  }
}
