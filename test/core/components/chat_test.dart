import 'package:collabo/core/components/chat/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('MessageBubble shows sender, text, time and reactions', (tester) async {
    String? reacted;
    var longPresses = 0;
    await pumpApp(
      tester,
      MessageBubble(
        isMine: false,
        senderName: 'Ada',
        time: DateTime(2026, 1, 1, 18, 5),
        text: 'Hi @sam welcome',
        reactions: const <BubbleReaction>[BubbleReaction(emoji: '👍', count: 2)],
        onReactionTap: (emoji) => reacted = emoji,
        onLongPress: () => longPresses++,
      ),
    );

    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Hi @sam welcome'), findsOneWidget);
    expect(find.text('6:05 PM'), findsOneWidget);
    await tester.tap(find.text('👍 2'));
    expect(reacted, '👍');
    await tester.longPress(find.text('Hi @sam welcome'));
    expect(longPresses, 1);
  });

  testWidgets('MessageBubble from me hides the sender and shows a reply', (tester) async {
    await pumpApp(
      tester,
      MessageBubble(
        isMine: true,
        senderName: 'Me',
        time: DateTime(2026, 1, 1, 9),
        text: 'On my way',
        replyToSender: 'Ada',
        replyToText: 'Where are you?',
      ),
    );

    expect(find.text('Me'), findsNothing);
    expect(find.text('On my way'), findsOneWidget);
    expect(find.text('Where are you?'), findsOneWidget);
    expect(find.text('9:00 AM'), findsOneWidget);
  });

  testWidgets('MessageBubble shows a file attachment and handles taps', (tester) async {
    int? tapped;
    await pumpApp(
      tester,
      MessageBubble(
        isMine: false,
        senderName: 'Ada',
        time: DateTime(2026, 1, 1, 9),
        attachments: const <BubbleAttachment>[
          BubbleAttachment(kind: BubbleAttachmentKind.file, name: 'notes.pdf'),
        ],
        onAttachmentTap: (index) => tapped = index,
      ),
    );

    expect(find.text('notes.pdf'), findsOneWidget);
    await tester.tap(find.text('notes.pdf'));
    expect(tapped, 0);
  });
}
