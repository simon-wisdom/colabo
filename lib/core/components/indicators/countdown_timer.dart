import 'dart:async';

import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:flutter/material.dart';

/// A live countdown to [target]. It updates every second and shows
/// [finishedLabel] when the time is reached.
class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    required this.target,
    super.key,
    this.style,
    this.finishedLabel = 'Started',
    this.onFinished,
    this.clock,
  });

  final DateTime target;
  final TextStyle? style;
  final String finishedLabel;
  final VoidCallback? onFinished;

  /// Replaces the real clock. Used by tests.
  final DateTime Function()? clock;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  Timer? _timer;
  late Duration _remaining;
  bool _finishedNotified = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _remaining = widget.target.difference(_now());
    _start();
  }

  @override
  void didUpdateWidget(CountdownTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _finishedNotified = false;
      _remaining = widget.target.difference(_now());
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    if (_remaining <= Duration.zero) {
      _notifyFinished();
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final remaining = widget.target.difference(_now());
    if (!mounted) return;
    setState(() => _remaining = remaining);
    if (remaining <= Duration.zero) {
      _timer?.cancel();
      _notifyFinished();
    }
  }

  void _notifyFinished() {
    if (_finishedNotified) return;
    _finishedNotified = true;
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final finished = _remaining <= Duration.zero;
    return Text(
      finished ? widget.finishedLabel : formatCountdown(_remaining),
      style: widget.style ?? context.text.titleSmall,
    );
  }
}
