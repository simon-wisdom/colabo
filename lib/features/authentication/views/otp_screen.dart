import 'dart:async';

import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/inputs/otp_input.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/validators.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:collabo/features/authentication/widgets/mock_mode_hint.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({required this.args, super.key});

  final PendingOtp args;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _cooldownSeconds = 30;

  final TextEditingController _controller = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _secondsLeft = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  /// On success the router opens the next screen, so nothing else is needed.
  Future<void> _verify(String code) async {
    final auth = context.read<AuthViewModel>();
    await auth.verifyOtp(phoneNumber: widget.args.phoneNumber, code: code);
    if (!mounted) return;
    if (auth.errorMessage != null) _controller.clear();
  }

  Future<void> _resend() async {
    final auth = context.read<AuthViewModel>();
    final ok = await auth.resendOtp(phoneNumber: widget.args.phoneNumber);
    if (!mounted || !ok) return;
    _startCooldown();
    AppSnackbar.info(context, 'We sent you a new code');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthLayout(
      title: 'Enter the code',
      subtitle: 'We sent a 6-digit code to ${maskPhone(widget.args.phoneNumber)}.',
      bottom: Center(
        child: _secondsLeft > 0
            ? Text(
                'Resend code in ${_secondsLeft}s',
                style: context.text.bodyMedium?.copyWith(color: context.muted),
              )
            : TextButton(
                onPressed: auth.isBusy ? null : _resend,
                child: const Text('Resend code'),
              ),
      ),
      children: <Widget>[
        OtpInput(
          controller: _controller,
          hasError: auth.errorMessage != null,
          enabled: !auth.isBusy,
          onChanged: (_) => auth.clearError(),
          onCompleted: _verify,
        ),
        if (auth.errorMessage != null) AuthErrorText(auth.errorMessage!),
        const SizedBox(height: AppSpacing.xl),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => PrimaryButton(
            label: 'Verify',
            isLoading: auth.isBusy,
            onPressed: _controller.text.length == 6 ? () => _verify(_controller.text) : null,
          ),
        ),
        const MockModeHint(
          text: 'Mock mode: any 6 digits work. 000000 is rejected so you can test the error.',
        ),
      ],
    );
  }
}
