import 'package:collabo/app/router/route_names.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/validators.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// The phone number form shared by Sign up and Login.
class PhoneEntryForm extends StatefulWidget {
  const PhoneEntryForm({required this.isSignUp, super.key});

  final bool isSignUp;

  @override
  State<PhoneEntryForm> createState() => _PhoneEntryFormState();
}

class _PhoneEntryFormState extends State<PhoneEntryForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthViewModel>();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final phone = normalizePhone(_controller.text);
    final ok = await auth.requestOtp(phoneNumber: phone, isSignUp: widget.isSignUp);
    if (!mounted || !ok) return;
    context.push(AppRoutes.otp);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppTextField(
            controller: _controller,
            label: 'Phone number',
            hint: '0801 234 5678',
            helperText: 'We will send you a 6-digit code',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            prefixIcon: Icons.phone_outlined,
            autofillHints: const <String>[AutofillHints.telephoneNumber],
            validator: validatePhone,
            onChanged: (_) => auth.clearError(),
            onSubmitted: (_) => _submit(),
          ),
          if (auth.errorMessage != null) AuthErrorText(auth.errorMessage!),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Continue',
            isLoading: auth.isBusy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
