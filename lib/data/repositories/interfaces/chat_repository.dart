import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/message.dart';
import 'package:collabo/data/models/paged.dart';

/// Group chat only. There is no one-on-one chat.
///
/// Implementations throw ApiException (section B) on failure.
abstract class ChatRepository {
  /// Older messages, newest first, by cursor.
  Future<Paged<Message>> getMessages(String groupId, {String? cursor});

  /// Live messages for a group. The mock emits fake ones; the backend supplies a real stream.
  Stream<Message> watchMessages(String groupId);

  /// Sends a message. Attachments must already be uploaded; the server decides the attachment type.
  Future<Message> sendMessage({required String groupId, String? body, List<MediaFile> attachments = const [], String? replyToMessageId, List<String> mentionedUserIds = const []});

  /// Adds a reaction.
  Future<Message> addReaction({required String groupId, required String messageId, required String emoji});

  /// Removes a reaction.
  Future<Message> removeReaction({required String groupId, required String messageId, required String emoji});
}
