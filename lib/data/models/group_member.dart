import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/public_profile.dart';

/// A member row on the Members screen.
class GroupMember {
  const GroupMember({
    required this.profile,
    required this.role,
    required this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      profile: PublicProfile.fromJson(json['profile'] as Map<String, dynamic>),
      role: GroupRole.fromJson(json['role'] as String),
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );
  }

  final PublicProfile profile;
  final GroupRole role;
  final DateTime joinedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'profile': profile.toJson(),
      'role': role.json,
      'joined_at': joinedAt.toIso8601String(),
    };
  }

  GroupMember copyWith({
    PublicProfile? profile,
    GroupRole? role,
    DateTime? joinedAt,
  }) {
    return GroupMember(
      profile: profile ?? this.profile,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
