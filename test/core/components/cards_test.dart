import 'package:collabo/core/components/cards/event_card.dart';
import 'package:collabo/core/components/cards/group_tile.dart';
import 'package:collabo/core/components/cards/person_card.dart';
import 'package:collabo/core/components/cards/poll_card.dart';
import 'package:collabo/core/components/cards/poll_option_bar.dart';
import 'package:collabo/core/components/cards/space_card.dart';
import 'package:collabo/core/models/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('GroupTile shows members, streak and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      GroupTile(
        name: 'Campus Friends',
        memberCount: 1200,
        streakCount: 5,
        isPrivate: true,
        onTap: () => taps++,
      ),
    );

    expect(find.text('Campus Friends'), findsOneWidget);
    expect(find.text('1.2K members'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    await tester.tap(find.text('Campus Friends'));
    expect(taps, 1);
  });

  testWidgets('SpaceCard shows followers and toggles follow', (tester) async {
    var toggles = 0;
    await pumpApp(
      tester,
      SpaceCard(
        name: 'Tech Talk',
        category: 'Technology',
        followerCount: 1200,
        onFollowToggle: () => toggles++,
      ),
    );

    expect(find.text('Technology · 1.2K followers'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    expect(toggles, 1);
  });

  testWidgets('SpaceCard shows Following when followed', (tester) async {
    await pumpApp(
      tester,
      SpaceCard(name: 'Tech Talk', followerCount: 10, isFollowing: true, onFollowToggle: () {}),
    );
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('PersonCard shows details and actions', (tester) async {
    var follows = 0;
    var adds = 0;
    await pumpApp(
      tester,
      SingleChildScrollView(
        child: PersonCard(
          name: 'Ada Lovelace',
          username: 'ada',
          bio: 'Loves maths',
          interests: const <String>['Music', 'Coding'],
          onFollowToggle: () => follows++,
          onAddToGroup: () => adds++,
        ),
      ),
    );

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('@ada'), findsOneWidget);
    expect(find.text('Loves maths'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    await tester.tap(find.byTooltip('Add to group'));
    expect(follows, 1);
    expect(adds, 1);
  });

  testWidgets('EventCard shows date, countdown and RSVP', (tester) async {
    final now = DateTime(2026, 11, 27, 12);
    EventRsvpOption? picked;
    await pumpApp(
      tester,
      SingleChildScrollView(
        child: EventCard(
          title: 'Game night',
          startsAt: now.add(const Duration(days: 1, hours: 2)),
          goingCount: 12,
          clock: () => now,
          onRsvp: (option) => picked = option,
        ),
      ),
    );

    expect(find.text('Game night'), findsOneWidget);
    expect(find.text('1d 02h 00m 00s'), findsOneWidget);
    expect(find.text('12 going'), findsOneWidget);
    await tester.tap(find.text('Maybe'));
    expect(picked, EventRsvpOption.maybe);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('PollCard shows tag, price, votes and time left', (tester) async {
    final now = DateTime(2026, 11, 27, 12);
    await pumpApp(
      tester,
      PollCard(
        question: 'Best jollof?',
        totalVotes: 45,
        isPaid: true,
        pricePerVote: const Money(10000),
        closesAt: now.add(const Duration(days: 3, hours: 1)),
        clock: () => now,
      ),
    );

    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('₦100'), findsOneWidget);
    expect(find.text('45 votes'), findsOneWidget);
    expect(find.text('3d left'), findsOneWidget);
  });

  testWidgets('PollCard shows Free and Closed', (tester) async {
    await pumpApp(
      tester,
      const PollCard(question: 'Pick one', totalVotes: 3, isClosed: true),
    );
    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Closed'), findsOneWidget);
  });

  testWidgets('PollOptionBar shows results and handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      PollOptionBar(
        text: 'Option A',
        percentage: 40,
        voteCount: 1200,
        onTap: () => taps++,
      ),
    );

    expect(find.text('Option A'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('1.2K votes'), findsOneWidget);
    await tester.tap(find.text('Option A'));
    expect(taps, 1);
  });

  testWidgets('PollOptionBar hides results when asked', (tester) async {
    await pumpApp(
      tester,
      const PollOptionBar(text: 'Option A', percentage: 40, showResults: false),
    );
    expect(find.text('40%'), findsNothing);
  });
}
