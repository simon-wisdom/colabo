import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/group.dart';
import 'package:collabo/data/models/group_invite.dart';
import 'package:collabo/data/models/group_member.dart';
import 'package:collabo/data/models/group_permissions.dart';
import 'package:collabo/data/models/group_streak.dart';
import 'package:collabo/data/models/paged.dart';

/// Groups, membership, invites, members and streaks. Group chat is in ChatRepository.
///
/// Implementations throw ApiException (section B) on failure.
abstract class GroupRepository {
  /// Groups the user belongs to.
  Future<Paged<Group>> getMyGroups({String? cursor});

  /// Public groups to join, and group search.
  Future<Paged<Group>> discoverGroups({String? query, String? cursor});

  /// Suggested groups for Home.
  Future<List<Group>> getSuggestedGroups({int limit = 10});

  /// One group (Group profile).
  Future<Group> getGroup(String groupId);

  /// Creates a group. Images must already be uploaded.
  Future<Group> createGroup({required String name, String? description, MediaFile? image, MediaFile? cover, required GroupPrivacy privacy});

  /// Edits a group (owner or admin).
  Future<Group> updateGroup(String groupId, {String? name, String? description, MediaFile? image, MediaFile? cover, GroupPrivacy? privacy, GroupPermissions? permissions});

  /// Joins a public group.
  Future<Group> joinGroup(String groupId);

  /// Leaves a group.
  Future<void> leaveGroup(String groupId);

  /// Deletes a group (owner).
  Future<void> deleteGroup(String groupId);

  /// Accepts an invite. A private group adds the user only after this.
  Future<Group> acceptInvite(String inviteId);

  /// Declines an invite.
  Future<void> declineInvite(String inviteId);

  /// Members list.
  Future<Paged<GroupMember>> getMembers(String groupId, {String? cursor});

  /// Pending invites for a private group.
  Future<List<GroupInvite>> getPendingInvites(String groupId);

  /// Invites a person. Not a connection request.
  Future<GroupInvite> inviteUser({required String groupId, required String userId});

  /// Groups the user may invite this person into (Add to Group).
  Future<List<Group>> getInvitableGroups({required String userId});

  /// Removes a member (owner or admin).
  Future<void> removeMember({required String groupId, required String userId});

  /// Changes a member role (owner or admin).
  Future<GroupMember> changeMemberRole({required String groupId, required String userId, required GroupRole role});

  /// Streak state. Counting rules live on the server.
  Future<GroupStreak> getStreak(String groupId);

  /// Turns streaks on or off and sets the timezone.
  Future<GroupStreak> updateStreakSettings({required String groupId, bool? enabled, String? timezone});

  /// Mutes or unmutes this group only.
  Future<void> setGroupNotificationsMuted({required String groupId, required bool muted});
}
