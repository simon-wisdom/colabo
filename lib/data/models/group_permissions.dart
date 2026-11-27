import 'package:collabo/data/models/enums.dart';

/// Who may do what inside a group. Proposed shape.
class GroupPermissions {
  const GroupPermissions({
    required this.whoCanInvite,
    required this.whoCanPost,
    required this.whoCanCreatePolls,
    required this.whoCanCreateEvents,
  });

  factory GroupPermissions.fromJson(Map<String, dynamic> json) {
    return GroupPermissions(
      whoCanInvite: GroupPermissionLevel.fromJson(json['who_can_invite'] as String),
      whoCanPost: GroupPermissionLevel.fromJson(json['who_can_post'] as String),
      whoCanCreatePolls: GroupPermissionLevel.fromJson(json['who_can_create_polls'] as String),
      whoCanCreateEvents: GroupPermissionLevel.fromJson(json['who_can_create_events'] as String),
    );
  }

  final GroupPermissionLevel whoCanInvite;
  final GroupPermissionLevel whoCanPost;
  final GroupPermissionLevel whoCanCreatePolls;
  final GroupPermissionLevel whoCanCreateEvents;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'who_can_invite': whoCanInvite.json,
      'who_can_post': whoCanPost.json,
      'who_can_create_polls': whoCanCreatePolls.json,
      'who_can_create_events': whoCanCreateEvents.json,
    };
  }

  GroupPermissions copyWith({
    GroupPermissionLevel? whoCanInvite,
    GroupPermissionLevel? whoCanPost,
    GroupPermissionLevel? whoCanCreatePolls,
    GroupPermissionLevel? whoCanCreateEvents,
  }) {
    return GroupPermissions(
      whoCanInvite: whoCanInvite ?? this.whoCanInvite,
      whoCanPost: whoCanPost ?? this.whoCanPost,
      whoCanCreatePolls: whoCanCreatePolls ?? this.whoCanCreatePolls,
      whoCanCreateEvents: whoCanCreateEvents ?? this.whoCanCreateEvents,
    );
  }
}
