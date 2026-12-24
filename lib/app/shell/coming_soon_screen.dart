import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/states/empty_state.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// TEMPORARY placeholder for a tab whose feature is not built yet.
/// The Profile placeholder has a Log out button so sign-in can be tested; the
/// real Log out lives in Settings (section L).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    required this.title,
    required this.icon,
    super.key,
    this.isProfile = false,
  });

  final String title;
  final IconData icon;
  final bool isProfile;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      body: Column(
        children: <Widget>[
          Expanded(
            child: EmptyState(
              title: '$title is coming soon',
              message: 'This tab is built in a later section.',
              icon: icon,
            ),
          ),
          if (isProfile)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: <Widget>[
                  PrimaryButton(
                    label: 'Log out',
                    onPressed: () => context.read<AuthViewModel>().logout(),
                  ),
                  if (kDebugMode) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      label: 'Open component gallery (dev)',
                      onPressed: () => context.push(AppRoutes.gallery),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryButton(
                      label: 'Open polls (dev)',
                      onPressed: () => context.push(AppRoutes.pollsDev),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
