import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/comment.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/paged.dart';
import 'package:collabo/data/models/post.dart';
import 'package:collabo/data/models/space.dart';

/// Spaces, posts and comments. Owners and admins publish.
///
/// Implementations throw ApiException (section B) on failure.
abstract class SpaceRepository {
  /// Spaces the user follows.
  Future<Paged<Space>> getFollowedSpaces({String? cursor});

  /// Spaces to discover, and space search.
  Future<Paged<Space>> discoverSpaces({String? query, String? cursor});

  /// Suggested spaces for Home.
  Future<List<Space>> getSuggestedSpaces({int limit = 10});

  /// One space.
  Future<Space> getSpace(String spaceId);

  /// Creates a space. Images must already be uploaded.
  Future<Space> createSpace({required String name, String? description, required String category, required SpaceVisibility visibility, MediaFile? image, MediaFile? cover});

  /// Edits a space (owner or admin).
  Future<Space> updateSpace(String spaceId, {String? name, String? description, String? category, SpaceVisibility? visibility, MediaFile? image, MediaFile? cover, bool? commentsEnabled});

  /// Follows a space.
  Future<void> followSpace(String spaceId);

  /// Unfollows a space.
  Future<void> unfollowSpace(String spaceId);

  /// Posts in a space.
  Future<Paged<Post>> getPosts(String spaceId, {String? cursor});

  /// One post.
  Future<Post> getPost(String postId);

  /// Creates a post (owner or admin).
  Future<Post> createPost({required String spaceId, String? body, List<MediaFile> images = const [], String? pollId});

  /// Edits a post (author).
  Future<Post> updatePost(String postId, {String? body, List<MediaFile>? images, String? pollId});

  /// Deletes a post.
  Future<void> deletePost(String postId);

  /// Reacts to a post.
  Future<Post> addPostReaction({required String postId, required String emoji});

  /// Removes a reaction from a post.
  Future<Post> removePostReaction({required String postId, required String emoji});

  /// Comments on a post, when the space allows them.
  Future<Paged<Comment>> getComments(String postId, {String? cursor});

  /// Adds a comment.
  Future<Comment> addComment({required String postId, required String body});
}
