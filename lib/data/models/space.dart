import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/public_profile.dart';

/// A public or controlled channel-like community.
class Space {
  const Space({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.visibility,
    this.image,
    this.cover,
    required this.followerCount,
    required this.isFollowedByMe,
    this.myRole,
    required this.commentsEnabled,
    required this.admins,
    required this.createdAt,
  });

  factory Space.fromJson(Map<String, dynamic> json) {
    return Space(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: json['category'] as String,
      visibility: SpaceVisibility.fromJson(json['visibility'] as String),
      image: json['image'] == null ? null : MediaFile.fromJson(json['image'] as Map<String, dynamic>),
      cover: json['cover'] == null ? null : MediaFile.fromJson(json['cover'] as Map<String, dynamic>),
      followerCount: json['follower_count'] as int,
      isFollowedByMe: json['is_followed_by_me'] as bool,
      myRole: json['my_role'] == null ? null : SpaceRole.fromJson(json['my_role'] as String),
      commentsEnabled: json['comments_enabled'] as bool,
      admins: (json['admins'] as List<dynamic>? ?? const <dynamic>[]).map((e) => PublicProfile.fromJson(e as Map<String, dynamic>)).toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? description;
  final String category;
  final SpaceVisibility visibility;
  final MediaFile? image;
  final MediaFile? cover;
  final int followerCount;
  final bool isFollowedByMe;
  final SpaceRole? myRole;
  final bool commentsEnabled;
  final List<PublicProfile> admins;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'visibility': visibility.json,
      'image': image?.toJson(),
      'cover': cover?.toJson(),
      'follower_count': followerCount,
      'is_followed_by_me': isFollowedByMe,
      'my_role': myRole?.json,
      'comments_enabled': commentsEnabled,
      'admins': admins.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Space copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    SpaceVisibility? visibility,
    MediaFile? image,
    MediaFile? cover,
    int? followerCount,
    bool? isFollowedByMe,
    SpaceRole? myRole,
    bool? commentsEnabled,
    List<PublicProfile>? admins,
    DateTime? createdAt,
  }) {
    return Space(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      visibility: visibility ?? this.visibility,
      image: image ?? this.image,
      cover: cover ?? this.cover,
      followerCount: followerCount ?? this.followerCount,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
      myRole: myRole ?? this.myRole,
      commentsEnabled: commentsEnabled ?? this.commentsEnabled,
      admins: admins ?? this.admins,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
