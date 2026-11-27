import 'package:collabo/data/models/app_notification.dart';
import 'package:collabo/data/models/notification_settings.dart';
import 'package:collabo/data/models/paged.dart';

/// Notification list and account-wide settings. Group-specific mute is on GroupRepository.
///
/// Implementations throw ApiException (section B) on failure.
abstract class NotificationRepository {
  /// Notifications, newest first.
  Future<Paged<AppNotification>> getNotifications({String? cursor});

  /// Unread count for the Home badge.
  Future<int> getUnreadCount();

  /// Marks one notification read.
  Future<void> markRead(String notificationId);

  /// Marks all read.
  Future<void> markAllRead();

  /// Account-wide settings.
  Future<NotificationSettings> getSettings();

  /// Saves account-wide settings.
  Future<NotificationSettings> updateSettings(NotificationSettings settings);

  /// Registers the device for push notifications.
  Future<void> registerDeviceToken({required String token, required String platform});
}
