import 'package:collabo/core/models/media_file.dart';

/// The signed-in account. Only this model carries a phone number.
class User {
  const User({
    required this.id,
    required this.phoneNumber,
    required this.displayName,
    required this.username,
    this.photo,
    this.bio,
    required this.interests,
    required this.followerCount,
    required this.followingCount,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phoneNumber: json['phone_number'] as String,
      displayName: json['display_name'] as String,
      username: json['username'] as String,
      photo: json['photo'] == null ? null : MediaFile.fromJson(json['photo'] as Map<String, dynamic>),
      bio: json['bio'] as String?,
      interests: (json['interests'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      followerCount: json['follower_count'] as int,
      followingCount: json['following_count'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String phoneNumber;
  final String displayName;
  final String username;
  final MediaFile? photo;
  final String? bio;
  final List<String> interests;
  final int followerCount;
  final int followingCount;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'phone_number': phoneNumber,
      'display_name': displayName,
      'username': username,
      'photo': photo?.toJson(),
      'bio': bio,
      'interests': interests,
      'follower_count': followerCount,
      'following_count': followingCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? phoneNumber,
    String? displayName,
    String? username,
    MediaFile? photo,
    String? bio,
    List<String>? interests,
    int? followerCount,
    int? followingCount,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      photo: photo ?? this.photo,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      followerCount: followerCount ?? this.followerCount,
      followingCount: followingCount ?? this.followingCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
