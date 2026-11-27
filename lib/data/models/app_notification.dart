import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/public_profile.dart';

/// A notification item. Named to avoid clashing with Flutter Notification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.targetType,
    required this.targetId,
    this.actor,
    required this.text,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      targetType: NotificationTargetType.fromJson(json['target_type'] as String),
      targetId: json['target_id'] as String,
      actor: json['actor'] == null ? null : PublicProfile.fromJson(json['actor'] as Map<String, dynamic>),
      text: json['text'] as String,
      isRead: json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final NotificationTargetType targetType;
  final String targetId;
  final PublicProfile? actor;
  final String text;
  final bool isRead;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'target_type': targetType.json,
      'target_id': targetId,
      'actor': actor?.toJson(),
      'text': text,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppNotification copyWith({
    String? id,
    NotificationTargetType? targetType,
    String? targetId,
    PublicProfile? actor,
    String? text,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      actor: actor ?? this.actor,
      text: text ?? this.text,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
