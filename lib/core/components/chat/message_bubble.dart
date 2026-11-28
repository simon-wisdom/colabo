import 'package:collabo/core/components/avatars/profile_avatar.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:flutter/material.dart';

enum BubbleAttachmentKind { image, video, file }

class BubbleAttachment {
  const BubbleAttachment({required this.kind, this.url, this.name});

  final BubbleAttachmentKind kind;
  final String? url;
  final String? name;
}

class BubbleReaction {
  const BubbleReaction({
    required this.emoji,
    required this.count,
    this.reactedByMe = false,
  });

  final String emoji;
  final int count;
  final bool reactedByMe;
}

/// A group chat message. Mine sit on the right in Electric Purple, others on the
/// left on a card. @mentions are highlighted.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.isMine,
    required this.time,
    super.key,
    this.text,
    this.senderName,
    this.senderImageUrl,
    this.showSender = true,
    this.replyToSender,
    this.replyToText,
    this.attachments = const <BubbleAttachment>[],
    this.reactions = const <BubbleReaction>[],
    this.onLongPress,
    this.onReplyTap,
    this.onAttachmentTap,
    this.onReactionTap,
    this.onAvatarTap,
  });

  final bool isMine;
  final DateTime time;
  final String? text;
  final String? senderName;
  final String? senderImageUrl;

  /// Set to false for consecutive messages from the same sender.
  final bool showSender;
  final String? replyToSender;
  final String? replyToText;
  final List<BubbleAttachment> attachments;
  final List<BubbleReaction> reactions;
  final VoidCallback? onLongPress;
  final VoidCallback? onReplyTap;
  final ValueChanged<int>? onAttachmentTap;
  final ValueChanged<String>? onReactionTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;
    final bubbleColor = isMine ? colors.primary : colors.surface;
    final textColor = isMine ? colors.onPrimary : colors.onSurface;
    const big = Radius.circular(AppRadius.xl);
    const small = Radius.circular(4);
    final radius = BorderRadius.only(
      topLeft: big,
      topRight: big,
      bottomLeft: isMine ? big : small,
      bottomRight: isMine ? small : big,
    );

    final bubble = GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: bubbleColor, borderRadius: radius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (!isMine && showSender && senderName != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  senderName!,
                  style: context.text.labelMedium?.copyWith(color: context.accent),
                ),
              ),
            if (replyToText != null)
              _ReplyQuote(
                sender: replyToSender,
                text: replyToText!,
                color: textColor,
                onTap: onReplyTap,
              ),
            for (var i = 0; i < attachments.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _AttachmentView(
                  attachment: attachments[i],
                  color: textColor,
                  onTap: onAttachmentTap == null ? null : () => onAttachmentTap!(i),
                ),
              ),
            if (text != null && text!.isNotEmpty)
              _MentionText(
                text: text!,
                color: textColor,
                mentionColor: isMine ? colors.onPrimary : context.accent,
              ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatTime(time),
                  style: context.text.bodySmall?.copyWith(color: textColor.withValues(alpha: 0.7)),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (!isMine) ...<Widget>[
              if (showSender)
                ProfileAvatar(
                  name: senderName ?? '',
                  imageUrl: senderImageUrl,
                  size: 32,
                  onTap: onAvatarTap,
                )
              else
                const SizedBox(width: 32),
              const SizedBox(width: AppSpacing.sm),
            ],
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: <Widget>[
                  bubble,
                  if (reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          for (final reaction in reactions)
                            _ReactionChip(
                              reaction: reaction,
                              onTap: onReactionTap == null
                                  ? null
                                  : () => onReactionTap!(reaction.emoji),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MentionText extends StatelessWidget {
  const _MentionText({
    required this.text,
    required this.color,
    required this.mentionColor,
  });

  final String text;
  final Color color;
  final Color mentionColor;

  @override
  Widget build(BuildContext context) {
    final base = context.text.bodyMedium?.copyWith(color: color);
    final mention = base?.copyWith(color: mentionColor, fontWeight: FontWeight.w700);
    final spans = <InlineSpan>[];
    var index = 0;
    for (final match in RegExp(r'@[\w.]+').allMatches(text)) {
      if (match.start > index) {
        spans.add(TextSpan(text: text.substring(index, match.start)));
      }
      spans.add(TextSpan(text: match.group(0), style: mention));
      index = match.end;
    }
    if (index < text.length) {
      spans.add(TextSpan(text: text.substring(index)));
    }
    return Text.rich(TextSpan(style: base, children: spans));
  }
}

class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({
    required this.text,
    required this.color,
    this.sender,
    this.onTap,
  });

  final String? sender;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ColoredBox(
            color: color.withValues(alpha: 0.12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 3, color: color),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (sender != null)
                            Text(
                              sender!,
                              style: context.text.labelMedium?.copyWith(color: color),
                            ),
                          Text(
                            text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentView extends StatelessWidget {
  const _AttachmentView({
    required this.attachment,
    required this.color,
    this.onTap,
  });

  final BubbleAttachment attachment;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (attachment.kind == BubbleAttachmentKind.file) {
      return GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.insert_drive_file_outlined, color: color),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                attachment.name ?? 'File',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }
    final isVideo = attachment.kind == BubbleAttachmentKind.video;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AppImage(
            url: attachment.url,
            width: 220,
            height: 160,
            borderRadius: BorderRadius.circular(AppRadius.md),
            placeholderIcon: isVideo ? Icons.videocam_outlined : Icons.image_outlined,
          ),
          if (isVideo)
            Icon(Icons.play_circle_fill_rounded, size: 44, color: context.colors.onPrimary),
        ],
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.reaction, this.onTap});

  final BubbleReaction reaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
        decoration: BoxDecoration(
          color: reaction.reactedByMe
              ? colors.primary.withValues(alpha: 0.25)
              : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: reaction.reactedByMe ? colors.primary : colors.outline,
          ),
        ),
        child: Text('${reaction.emoji} ${reaction.count}', style: context.text.labelMedium),
      ),
    );
  }
}
