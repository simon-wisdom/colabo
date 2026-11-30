import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:collabo/features/authentication/widgets/phone_entry_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Create your account',
      subtitle: 'Enter your phone number to get started.',
      bottom: SecondaryButton(
        label: 'I already have an account',
        onPressed: () => context.pushReplacement(AppRoutes.login),
      ),
      children: const <Widget>[PhoneEntryForm(isSignUp: true)],
    );
  }
}
