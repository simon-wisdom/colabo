import 'package:collabo/core/result/async_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String describe(AsyncState<int> state) {
    return state.when(
      loading: () => 'loading',
      empty: () => 'empty',
      failure: (message) => 'failure $message',
      data: (value) => 'data $value',
    );
  }

  test('when covers all four states', () {
    expect(describe(const AsyncState<int>.loading()), 'loading');
    expect(describe(const AsyncState<int>.empty()), 'empty');
    expect(describe(const AsyncState<int>.failure('x')), 'failure x');
    expect(describe(const AsyncState<int>.data(3)), 'data 3');
  });

  test('fromList is empty for an empty list', () {
    expect(AsyncState.fromList<int>(<int>[]).isEmpty, isTrue);
    expect(AsyncState.fromList<int>(<int>[1]).hasData, isTrue);
  });

  test('dataOrNull returns data only for data', () {
    expect(const AsyncState<int>.data(5).dataOrNull, 5);
    expect(const AsyncState<int>.loading().dataOrNull, isNull);
  });
}
