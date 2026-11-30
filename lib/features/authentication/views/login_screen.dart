import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:collabo/features/authentication/widgets/phone_entry_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expired = context.select<AuthViewModel, bool>((auth) => auth.sessionExpired);
    return AuthLayout(
      title: 'Welcome back',
      subtitle: 'Log in with your phone number.',
      bottom: SecondaryButton(
        label: 'Create a new account',
        onPressed: () => context.pushReplacement(AppRoutes.signUp),
      ),
      children: <Widget>[
        if (expired) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.lock_clock_outlined, color: context.colors.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Your session has expired. Please log in again.',
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const PhoneEntryForm(isSignUp: false),
      ],
    );
  }
}
