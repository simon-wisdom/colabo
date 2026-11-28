import 'package:collabo/core/utils/text_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two words give two initials', () {
    expect(initialsOf('Simon-Wisdom Ogar'), 'SO');
    expect(initialsOf('  ada   lovelace '), 'AL');
  });

  test('one word gives one initial', () {
    expect(initialsOf('Ada'), 'A');
  });

  test('empty gives a question mark', () {
    expect(initialsOf(''), '?');
    expect(initialsOf('   '), '?');
  });
}
