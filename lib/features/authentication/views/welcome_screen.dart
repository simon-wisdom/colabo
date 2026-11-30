import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/features/authentication/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The start screen for people who are not signed in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showAppBar: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      body: Column(
        children: <Widget>[
          const Spacer(),
          const BrandMark(),
          const Spacer(),
          PrimaryButton(
            label: 'Create account',
            onPressed: () => context.push(AppRoutes.signUp),
          ),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
            label: 'Log in',
            onPressed: () => context.push(AppRoutes.login),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
