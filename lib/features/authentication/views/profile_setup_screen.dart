import 'package:collabo/core/components/avatars/profile_avatar.dart';
import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/chips/interest_chip.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/components/media/image_picker_sheet.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/validators.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/user_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/features/authentication/viewmodels/auth_viewmodel.dart';
import 'package:collabo/features/authentication/viewmodels/profile_setup_viewmodel.dart';
import 'package:collabo/features/authentication/widgets/auth_layout.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileSetupViewModel>(
      create: (context) => ProfileSetupViewModel(
        userRepository: context.read<UserRepository>(),
        mediaRepository: context.read<MediaRepository>(),
        imagePicker: context.read<ImagePickerService>(),
      ),
      child: const _ProfileSetupView(),
    );
  }
}

class _ProfileSetupView extends StatefulWidget {
  const _ProfileSetupView();

  @override
  State<_ProfileSetupView> createState() => _ProfileSetupViewState();
}

class _ProfileSetupViewState extends State<_ProfileSetupView> {
  static const List<String> _interestOptions = <String>[
    'Music', 'Football', 'Tech', 'Fashion', 'Travel', 'Gaming',
    'Food', 'Movies', 'Business', 'Faith', 'Art', 'Fitness',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _bio = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final vm = context.read<ProfileSetupViewModel>();
    final choice = await showImagePickerSheet(context, allowRemove: vm.photo != null);
    if (!mounted || choice == null) return;
    switch (choice) {
      case ImagePickChoice.camera:
        await vm.pickPhoto(ImagePickSource.camera);
      case ImagePickChoice.gallery:
        await vm.pickPhoto(ImagePickSource.gallery);
      case ImagePickChoice.remove:
        vm.removePhoto();
    }
    if (!mounted) return;
    final message = vm.photoMessage;
    if (message != null) AppSnackbar.error(context, message);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthViewModel>();
    final vm = context.read<ProfileSetupViewModel>();
    final user = await vm.submit(displayName: _name.text, bio: _bio.text);
    if (!mounted || user == null) return;
    auth.onProfileCompleted(user);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileSetupViewModel>();
    return AuthLayout(
      showAppBar: false,
      title: 'Set up your profile',
      subtitle: 'Add a name and a photo so people recognise you.',
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Stack(
                  children: <Widget>[
                    ListenableBuilder(
                      listenable: _name,
                      builder: (context, _) => ProfileAvatar(
                        name: _name.text,
                        localPath: vm.photo?.localPath,
                        size: 112,
                        onTap: _pickPhoto,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: IconActionButton(
                        icon: Icons.photo_camera_outlined,
                        tooltip: 'Change photo',
                        size: 40,
                        isFilled: true,
                        onPressed: _pickPhoto,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _name,
                label: 'Display name',
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 40,
                validator: validateDisplayName,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _bio,
                label: 'Bio (optional)',
                hint: 'Tell people about yourself',
                maxLines: 3,
                maxLength: 160,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Your interests', style: context.text.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Pick up to ${ProfileSetupViewModel.maxInterests}.',
                style: context.text.bodySmall?.copyWith(color: context.muted),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final option in _interestOptions)
                    InterestChip(
                      label: option,
                      selected: vm.interests.contains(option),
                      onSelected: (selected) {
                        final ok = vm.toggleInterest(option, selected: selected);
                        if (!ok) {
                          AppSnackbar.info(
                            context,
                            'You can pick up to ${ProfileSetupViewModel.maxInterests} interests',
                          );
                        }
                      },
                    ),
                ],
              ),
              if (vm.errorMessage != null) AuthErrorText(vm.errorMessage!),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: 'Continue',
                isLoading: vm.isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
