import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/public_profile.dart';
import 'package:collabo/data/models/reaction.dart';

/// A space post.
class Post {
  const Post({
    required this.id,
    required this.spaceId,
    required this.author,
    this.body,
    required this.images,
    required this.reactions,
    required this.commentCount,
    required this.commentsEnabled,
    this.pollId,
    required this.canEdit,
    required this.canDelete,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as String,
      spaceId: json['space_id'] as String,
      author: PublicProfile.fromJson(json['author'] as Map<String, dynamic>),
      body: json['body'] as String?,
      images: (json['images'] as List<dynamic>? ?? const <dynamic>[]).map((e) => MediaFile.fromJson(e as Map<String, dynamic>)).toList(),
      reactions: (json['reactions'] as List<dynamic>? ?? const <dynamic>[]).map((e) => Reaction.fromJson(e as Map<String, dynamic>)).toList(),
      commentCount: json['comment_count'] as int,
      commentsEnabled: json['comments_enabled'] as bool,
      pollId: json['poll_id'] as String?,
      canEdit: json['can_edit'] as bool,
      canDelete: json['can_delete'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String spaceId;
  final PublicProfile author;
  final String? body;
  final List<MediaFile> images;
  final List<Reaction> reactions;
  final int commentCount;
  final bool commentsEnabled;
  final String? pollId;
  final bool canEdit;
  final bool canDelete;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'space_id': spaceId,
      'author': author.toJson(),
      'body': body,
      'images': images.map((e) => e.toJson()).toList(),
      'reactions': reactions.map((e) => e.toJson()).toList(),
      'comment_count': commentCount,
      'comments_enabled': commentsEnabled,
      'poll_id': pollId,
      'can_edit': canEdit,
      'can_delete': canDelete,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Post copyWith({
    String? id,
    String? spaceId,
    PublicProfile? author,
    String? body,
    List<MediaFile>? images,
    List<Reaction>? reactions,
    int? commentCount,
    bool? commentsEnabled,
    String? pollId,
    bool? canEdit,
    bool? canDelete,
    DateTime? createdAt,
  }) {
    return Post(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      author: author ?? this.author,
      body: body ?? this.body,
      images: images ?? this.images,
      reactions: reactions ?? this.reactions,
      commentCount: commentCount ?? this.commentCount,
      commentsEnabled: commentsEnabled ?? this.commentsEnabled,
      pollId: pollId ?? this.pollId,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
