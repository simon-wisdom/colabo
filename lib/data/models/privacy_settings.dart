import 'package:collabo/data/models/enums.dart';

/// Who can find and invite the user.
class PrivacySettings {
  const PrivacySettings({
    required this.whoCanFindMe,
    required this.whoCanInviteMe,
  });

  factory PrivacySettings.fromJson(Map<String, dynamic> json) {
    return PrivacySettings(
      whoCanFindMe: ProfileDiscoverability.fromJson(json['who_can_find_me'] as String),
      whoCanInviteMe: InvitePermission.fromJson(json['who_can_invite_me'] as String),
    );
  }

  final ProfileDiscoverability whoCanFindMe;
  final InvitePermission whoCanInviteMe;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'who_can_find_me': whoCanFindMe.json,
      'who_can_invite_me': whoCanInviteMe.json,
    };
  }

  PrivacySettings copyWith({
    ProfileDiscoverability? whoCanFindMe,
    InvitePermission? whoCanInviteMe,
  }) {
    return PrivacySettings(
      whoCanFindMe: whoCanFindMe ?? this.whoCanFindMe,
      whoCanInviteMe: whoCanInviteMe ?? this.whoCanInviteMe,
    );
  }
}
