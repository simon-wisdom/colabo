import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/features/authentication/widgets/brand_mark.dart';
import 'package:flutter/material.dart';

/// Shown while the stored session is checked. The router moves on by itself.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      showAppBar: false,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            BrandMark(size: 80, showTagline: false),
            SizedBox(height: AppSpacing.xl),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
