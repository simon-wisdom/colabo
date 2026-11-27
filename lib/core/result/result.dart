import 'package:collabo/core/network/api_exception.dart';

/// The outcome of a call: a value or an [ApiException].
sealed class Result<T> {
  const Result();

  /// Runs [action] and turns any failure into a [Failure].
  static Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } on ApiException catch (error) {
      return Failure<T>(error);
    } on Object catch (error) {
      return Failure<T>(ApiException.unknown(error.toString()));
    }
  }

  R when<R>({
    required R Function(T data) success,
    required R Function(ApiException error) failure,
  }) {
    return switch (this) {
      Success<T>(data: final value) => success(value),
      Failure<T>(error: final error) => failure(error),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final ApiException error;
}
