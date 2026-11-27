import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/public_profile.dart';

/// An invitation to join a group. The invitee accepts on Group profile.
class GroupInvite {
  const GroupInvite({
    required this.id,
    required this.groupId,
    required this.groupName,
    this.groupImage,
    required this.invitee,
    required this.invitedBy,
    required this.status,
    required this.createdAt,
  });

  factory GroupInvite.fromJson(Map<String, dynamic> json) {
    return GroupInvite(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      groupName: json['group_name'] as String,
      groupImage: json['group_image'] == null ? null : MediaFile.fromJson(json['group_image'] as Map<String, dynamic>),
      invitee: PublicProfile.fromJson(json['invitee'] as Map<String, dynamic>),
      invitedBy: PublicProfile.fromJson(json['invited_by'] as Map<String, dynamic>),
      status: InvitationStatus.fromJson(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String groupId;
  final String groupName;
  final MediaFile? groupImage;
  final PublicProfile invitee;
  final PublicProfile invitedBy;
  final InvitationStatus status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'group_id': groupId,
      'group_name': groupName,
      'group_image': groupImage?.toJson(),
      'invitee': invitee.toJson(),
      'invited_by': invitedBy.toJson(),
      'status': status.json,
      'created_at': createdAt.toIso8601String(),
    };
  }

  GroupInvite copyWith({
    String? id,
    String? groupId,
    String? groupName,
    MediaFile? groupImage,
    PublicProfile? invitee,
    PublicProfile? invitedBy,
    InvitationStatus? status,
    DateTime? createdAt,
  }) {
    return GroupInvite(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      groupImage: groupImage ?? this.groupImage,
      invitee: invitee ?? this.invitee,
      invitedBy: invitedBy ?? this.invitedBy,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
