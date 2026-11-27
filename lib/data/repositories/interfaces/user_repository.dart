import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/paged.dart';
import 'package:collabo/data/models/privacy_settings.dart';
import 'package:collabo/data/models/public_profile.dart';
import 'package:collabo/data/models/user.dart';

/// Profiles, following, blocking and privacy.
///
/// Implementations throw ApiException (section B) on failure.
abstract class UserRepository {
  /// The signed-in user.
  Future<User> getMe();

  /// Edits the own profile. Photo must already be uploaded.
  Future<User> updateMyProfile({String? displayName, String? username, String? bio, List<String>? interests, MediaFile? photo});

  /// A public profile. Never includes a phone number.
  Future<PublicProfile> getProfile(String userId);

  /// Meet People and people search. Results follow privacy settings.
  Future<Paged<PublicProfile>> discoverPeople({String? query, String? cursor});

  /// Accounts that follow this user.
  Future<Paged<PublicProfile>> getFollowers(String userId, {String? cursor});

  /// Accounts this user follows.
  Future<Paged<PublicProfile>> getFollowing(String userId, {String? cursor});

  /// Follows a user.
  Future<void> followUser(String userId);

  /// Unfollows a user.
  Future<void> unfollowUser(String userId);

  /// Blocks a user.
  Future<void> blockUser(String userId);

  /// Unblocks a user.
  Future<void> unblockUser(String userId);

  /// Blocked accounts list.
  Future<Paged<PublicProfile>> getBlockedUsers({String? cursor});

  /// Who can find me and invite me.
  Future<PrivacySettings> getPrivacySettings();

  /// Saves privacy settings.
  Future<PrivacySettings> updatePrivacySettings(PrivacySettings settings);
}
