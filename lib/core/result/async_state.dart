/// What a screen is showing: loading, error, empty or data.
/// Every ViewModel exposes one of these, and every screen renders all four.
sealed class AsyncState<T> {
  const AsyncState();

  const factory AsyncState.loading() = AsyncLoading<T>;
  const factory AsyncState.empty() = AsyncEmpty<T>;
  const factory AsyncState.failure(String message) = AsyncFailure<T>;
  const factory AsyncState.data(T data) = AsyncData<T>;

  /// Empty when [items] is empty, otherwise data.
  static AsyncState<List<E>> fromList<E>(List<E> items) {
    return items.isEmpty
        ? AsyncEmpty<List<E>>()
        : AsyncData<List<E>>(items);
  }

  bool get isLoading => this is AsyncLoading<T>;
  bool get isEmpty => this is AsyncEmpty<T>;
  bool get isFailure => this is AsyncFailure<T>;
  bool get hasData => this is AsyncData<T>;

  T? get dataOrNull {
    final state = this;
    return state is AsyncData<T> ? state.data : null;
  }

  R when<R>({
    required R Function() loading,
    required R Function() empty,
    required R Function(String message) failure,
    required R Function(T data) data,
  }) {
    return switch (this) {
      AsyncLoading<T>() => loading(),
      AsyncEmpty<T>() => empty(),
      AsyncFailure<T>(message: final text) => failure(text),
      AsyncData<T>(data: final value) => data(value),
    };
  }
}

final class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

final class AsyncEmpty<T> extends AsyncState<T> {
  const AsyncEmpty();
}

final class AsyncFailure<T> extends AsyncState<T> {
  const AsyncFailure(this.message);

  final String message;
}

final class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.data);

  final T data;
}
