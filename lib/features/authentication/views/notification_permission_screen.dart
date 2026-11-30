import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Explains why Colabo wants to send notifications, then asks. Allowing and
/// skipping both continue to Home.
class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return AuthLayout(
      showAppBar: false,
      title: 'Stay in the loop',
      subtitle: 'Turn on notifications so you never miss what matters.',
      children: <Widget>[
        const _Reason(icon: Icons.chat_bubble_outline_rounded, text: 'New messages in your groups'),
        const _Reason(icon: Icons.group_add_outlined, text: 'Invitations to join groups'),
        const _Reason(icon: Icons.how_to_vote_outlined, text: 'Poll results and closing reminders'),
        const _Reason(icon: Icons.event_outlined, text: 'Events that are about to start'),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: 'Allow notifications',
          isLoading: auth.isBusy,
          onPressed: () => auth.completeOnboarding(requestPermission: true),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: auth.isBusy ? null : () => auth.completeOnboarding(requestPermission: false),
            child: const Text('Not now'),
          ),
        ),
      ],
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: context.colors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: context.text.bodyLarge)),
        ],
      ),
    );
  }
}
