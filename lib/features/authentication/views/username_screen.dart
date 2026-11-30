import 'dart:async';

import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/validators.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum _Availability { idle, invalid, checking, available, taken, failed }

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  _Availability _availability = _Availability.idle;
  String? _invalidMessage;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String raw) {
    context.read<AuthViewModel>().clearError();
    _debounce?.cancel();
    final value = raw.trim();
    if (value.isEmpty) {
      setState(() => _availability = _Availability.idle);
      return;
    }
    final problem = validateUsername(value);
    if (problem != null) {
      setState(() {
        _availability = _Availability.invalid;
        _invalidMessage = problem;
      });
      return;
    }
    setState(() => _availability = _Availability.checking);
    _debounce = Timer(const Duration(milliseconds: 400), () => _check(value));
  }

  Future<void> _check(String value) async {
    try {
      final available = await context.read<AuthViewModel>().isUsernameAvailable(value);
      if (!mounted || _controller.text.trim() != value) return;
      setState(() => _availability = available ? _Availability.available : _Availability.taken);
    } on Object {
      if (!mounted) return;
      setState(() => _availability = _Availability.failed);
    }
  }

  Future<void> _continue() async {
    await context.read<AuthViewModel>().setUsername(_controller.text.trim());
    if (!mounted) return;
    final message = context.read<AuthViewModel>().errorMessage;
    if (message != null) setState(() => _availability = _Availability.taken);
  }

  Widget _status(BuildContext context) {
    final style = context.text.bodyMedium;
    switch (_availability) {
      case _Availability.idle:
        return const SizedBox.shrink();
      case _Availability.invalid:
        return Text(_invalidMessage ?? '', style: style?.copyWith(color: context.colors.error));
      case _Availability.checking:
        return Row(
          children: <Widget>[
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: AppSpacing.sm),
            Text('Checking…', style: style?.copyWith(color: context.muted)),
          ],
        );
      case _Availability.available:
        return Row(
          children: <Widget>[
            Icon(Icons.check_circle_rounded, size: 18, color: context.success),
            const SizedBox(width: AppSpacing.sm),
            Text('Username is available', style: style),
          ],
        );
      case _Availability.taken:
        return Text('That username is taken', style: style?.copyWith(color: context.colors.error));
      case _Availability.failed:
        return Text(
          'Could not check this username. Try again.',
          style: style?.copyWith(color: context.colors.error),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthLayout(
      showAppBar: false,
      title: 'Choose a username',
      subtitle: 'This is how people will find you on Colabo. You can change it later.',
      children: <Widget>[
        AppTextField(
          controller: _controller,
          label: 'Username',
          hint: 'for example ada_lovelace',
          prefixIcon: Icons.alternate_email_rounded,
          textInputAction: TextInputAction.done,
          autofocus: true,
          maxLength: 20,
          onChanged: _onChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        _status(context),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: 'Continue',
          isLoading: auth.isBusy,
          onPressed: _availability == _Availability.available ? _continue : null,
        ),
      ],
    );
  }
}
