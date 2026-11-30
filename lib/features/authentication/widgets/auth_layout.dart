import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// Shared layout for the auth screens: a title, a subtitle and the content.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.bottom,
    this.showAppBar = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// Shown below the content, for example a link to another screen.
  final Widget? bottom;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showAppBar: showAppBar,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(title, style: context.text.headlineMedium),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                style: context.text.bodyLarge?.copyWith(color: context.muted),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            ...children,
            if (bottom != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              bottom!,
            ],
          ],
        ),
      ),
    );
  }
}

/// A red error line under a form.
class AuthErrorText extends StatelessWidget {
  const AuthErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(
        message,
        style: context.text.bodyMedium?.copyWith(color: context.colors.error),
      ),
    );
  }
}
