import 'package:collabo/core/network/api_exception.dart';
import 'package:collabo/core/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('guard returns Success for a value', () async {
    final result = await Result.guard<int>(() async => 7);
    expect(result, isA<Success<int>>());
    expect((result as Success<int>).data, 7);
  });

  test('guard keeps an ApiException', () async {
    final result = await Result.guard<int>(
      () async => throw const ApiException.network(),
    );
    expect(result, isA<Failure<int>>());
    expect((result as Failure<int>).error.type, ApiErrorType.network);
  });

  test('guard wraps other errors as unknown', () async {
    final result = await Result.guard<int>(() async => throw StateError('x'));
    expect(result, isA<Failure<int>>());
    expect((result as Failure<int>).error.type, ApiErrorType.unknown);
  });

  test('when picks the right branch', () {
    const Result<int> ok = Success<int>(1);
    final text = ok.when(success: (v) => 'ok $v', failure: (e) => 'bad');
    expect(text, 'ok 1');
  });
}
