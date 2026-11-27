import 'package:collabo/core/models/media_file.dart';

/// Public view of a person. Never contains a phone number or private details.
class PublicProfile {
  const PublicProfile({
    required this.id,
    required this.displayName,
    required this.username,
    this.photo,
    this.bio,
    required this.interests,
    required this.followerCount,
    required this.followingCount,
    required this.isFollowedByMe,
  });

  factory PublicProfile.fromJson(Map<String, dynamic> json) {
    return PublicProfile(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      username: json['username'] as String,
      photo: json['photo'] == null ? null : MediaFile.fromJson(json['photo'] as Map<String, dynamic>),
      bio: json['bio'] as String?,
      interests: (json['interests'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      followerCount: json['follower_count'] as int,
      followingCount: json['following_count'] as int,
      isFollowedByMe: json['is_followed_by_me'] as bool,
    );
  }

  final String id;
  final String displayName;
  final String username;
  final MediaFile? photo;
  final String? bio;
  final List<String> interests;
  final int followerCount;
  final int followingCount;
  final bool isFollowedByMe;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'display_name': displayName,
      'username': username,
      'photo': photo?.toJson(),
      'bio': bio,
      'interests': interests,
      'follower_count': followerCount,
      'following_count': followingCount,
      'is_followed_by_me': isFollowedByMe,
    };
  }

  PublicProfile copyWith({
    String? id,
    String? displayName,
    String? username,
    MediaFile? photo,
    String? bio,
    List<String>? interests,
    int? followerCount,
    int? followingCount,
    bool? isFollowedByMe,
  }) {
    return PublicProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      photo: photo ?? this.photo,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
    );
  }
}
