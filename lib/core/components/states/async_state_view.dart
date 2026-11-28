import 'package:collabo/core/components/states/empty_state.dart';
import 'package:collabo/core/components/states/error_state.dart';
import 'package:collabo/core/components/states/loading_state.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:flutter/material.dart';

/// Renders an [AsyncState]: loading, empty, error or data. Use it on every screen
/// so the four states always look the same.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    required this.state,
    required this.builder,
    super.key,
    this.onRetry,
    this.loading,
    this.empty,
  });

  final AsyncState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;

  /// Replaces the default loading widget.
  final Widget? loading;

  /// Replaces the default empty widget.
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    return state.when(
      loading: () => loading ?? const LoadingState(),
      empty: () => empty ?? const EmptyState(title: 'Nothing here yet'),
      failure: (message) => ErrorState(message: message, onRetry: onRetry),
      data: (data) => builder(context, data),
    );
  }
}
