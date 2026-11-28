import 'package:collabo/core/components/avatars/group_avatar.dart';
import 'package:collabo/core/components/avatars/profile_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('ProfileAvatar shows initials without a picture', (tester) async {
    await pumpApp(tester, const ProfileAvatar(name: 'Simon Ogar'));
    expect(find.text('SO'), findsOneWidget);
  });

  testWidgets('ProfileAvatar handles taps', (tester) async {
    var taps = 0;
    await pumpApp(
      tester,
      ProfileAvatar(name: 'Ada Lovelace', onTap: () => taps++),
    );

    await tester.tap(find.text('AL'));
    expect(taps, 1);
  });

  testWidgets('GroupAvatar shows initials without a picture', (tester) async {
    await pumpApp(tester, const GroupAvatar(name: 'Campus Friends'));
    expect(find.text('CF'), findsOneWidget);
  });
}
