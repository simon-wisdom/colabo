import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/group_invite.dart';
import 'package:collabo/data/models/group_permissions.dart';
import 'package:collabo/data/models/group_streak.dart';

/// A group as shown in lists, Discover and Group profile.
class Group {
  const Group({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.cover,
    required this.privacy,
    required this.memberCount,
    this.myRole,
    this.pendingInvite,
    required this.streak,
    required this.permissions,
    required this.notificationsMuted,
    required this.createdAt,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      image: json['image'] == null ? null : MediaFile.fromJson(json['image'] as Map<String, dynamic>),
      cover: json['cover'] == null ? null : MediaFile.fromJson(json['cover'] as Map<String, dynamic>),
      privacy: GroupPrivacy.fromJson(json['privacy'] as String),
      memberCount: json['member_count'] as int,
      myRole: json['my_role'] == null ? null : GroupRole.fromJson(json['my_role'] as String),
      pendingInvite: json['pending_invite'] == null ? null : GroupInvite.fromJson(json['pending_invite'] as Map<String, dynamic>),
      streak: GroupStreak.fromJson(json['streak'] as Map<String, dynamic>),
      permissions: GroupPermissions.fromJson(json['permissions'] as Map<String, dynamic>),
      notificationsMuted: json['notifications_muted'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? description;
  final MediaFile? image;
  final MediaFile? cover;
  final GroupPrivacy privacy;
  final int memberCount;
  final GroupRole? myRole;
  final GroupInvite? pendingInvite;
  final GroupStreak streak;
  final GroupPermissions permissions;
  final bool notificationsMuted;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'image': image?.toJson(),
      'cover': cover?.toJson(),
      'privacy': privacy.json,
      'member_count': memberCount,
      'my_role': myRole?.json,
      'pending_invite': pendingInvite?.toJson(),
      'streak': streak.toJson(),
      'permissions': permissions.toJson(),
      'notifications_muted': notificationsMuted,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Group copyWith({
    String? id,
    String? name,
    String? description,
    MediaFile? image,
    MediaFile? cover,
    GroupPrivacy? privacy,
    int? memberCount,
    GroupRole? myRole,
    GroupInvite? pendingInvite,
    GroupStreak? streak,
    GroupPermissions? permissions,
    bool? notificationsMuted,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      cover: cover ?? this.cover,
      privacy: privacy ?? this.privacy,
      memberCount: memberCount ?? this.memberCount,
      myRole: myRole ?? this.myRole,
      pendingInvite: pendingInvite ?? this.pendingInvite,
      streak: streak ?? this.streak,
      permissions: permissions ?? this.permissions,
      notificationsMuted: notificationsMuted ?? this.notificationsMuted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
