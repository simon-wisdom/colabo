import 'package:collabo/data/models/attachment.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/public_profile.dart';
import 'package:collabo/data/models/reaction.dart';

/// A group chat message. groupId and senderId only; there is no recipient.
class Message {
  const Message({
    required this.id,
    required this.groupId,
    required this.senderId,
    required this.sender,
    required this.type,
    this.body,
    required this.createdAt,
    this.replyToMessageId,
    required this.reactions,
    required this.attachments,
    required this.mentionedUserIds,
    this.pollId,
    this.eventId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      senderId: json['sender_id'] as String,
      sender: PublicProfile.fromJson(json['sender'] as Map<String, dynamic>),
      type: MessageType.fromJson(json['type'] as String),
      body: json['body'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      replyToMessageId: json['reply_to_message_id'] as String?,
      reactions: (json['reactions'] as List<dynamic>? ?? const <dynamic>[]).map((e) => Reaction.fromJson(e as Map<String, dynamic>)).toList(),
      attachments: (json['attachments'] as List<dynamic>? ?? const <dynamic>[]).map((e) => Attachment.fromJson(e as Map<String, dynamic>)).toList(),
      mentionedUserIds: (json['mentioned_user_ids'] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toList(),
      pollId: json['poll_id'] as String?,
      eventId: json['event_id'] as String?,
    );
  }

  final String id;
  final String groupId;
  final String senderId;
  final PublicProfile sender;
  final MessageType type;
  final String? body;
  final DateTime createdAt;
  final String? replyToMessageId;
  final List<Reaction> reactions;
  final List<Attachment> attachments;
  final List<String> mentionedUserIds;
  final String? pollId;
  final String? eventId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'group_id': groupId,
      'sender_id': senderId,
      'sender': sender.toJson(),
      'type': type.json,
      'body': body,
      'created_at': createdAt.toIso8601String(),
      'reply_to_message_id': replyToMessageId,
      'reactions': reactions.map((e) => e.toJson()).toList(),
      'attachments': attachments.map((e) => e.toJson()).toList(),
      'mentioned_user_ids': mentionedUserIds,
      'poll_id': pollId,
      'event_id': eventId,
    };
  }

  Message copyWith({
    String? id,
    String? groupId,
    String? senderId,
    PublicProfile? sender,
    MessageType? type,
    String? body,
    DateTime? createdAt,
    String? replyToMessageId,
    List<Reaction>? reactions,
    List<Attachment>? attachments,
    List<String>? mentionedUserIds,
    String? pollId,
    String? eventId,
  }) {
    return Message(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      senderId: senderId ?? this.senderId,
      sender: sender ?? this.sender,
      type: type ?? this.type,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      reactions: reactions ?? this.reactions,
      attachments: attachments ?? this.attachments,
      mentionedUserIds: mentionedUserIds ?? this.mentionedUserIds,
      pollId: pollId ?? this.pollId,
      eventId: eventId ?? this.eventId,
    );
  }
}
