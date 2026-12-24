import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/feedback/app_bottom_sheet.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/layout/settings_tile.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/components/media/image_picker_sheet.dart';
import 'package:collabo/core/components/media/image_preview.dart';
import 'package:collabo/core/components/money/test_mode_badge.dart';
import 'package:collabo/core/components/states/error_state.dart';
import 'package:collabo/core/components/states/loading_state.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/date_format.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/repositories/interfaces/media_repository.dart';
import 'package:collabo/data/repositories/interfaces/poll_repository.dart';
import 'package:collabo/data/services/image_picker_service.dart';
import 'package:collabo/features/polls/viewmodels/create_poll_viewmodel.dart';
import 'package:collabo/features/polls/widgets/poll_publish_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Create a poll for a group or a Space, or edit one (when [pollId] is set).
/// Pops with the saved Poll.
class CreatePollScreen extends StatelessWidget {
  const CreatePollScreen({
    required this.targetType,
    required this.targetId,
    super.key,
    this.pollId,
  });

  final PollTargetType targetType;
  final String targetId;
  final String? pollId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CreatePollViewModel>(
      create: (context) {
        final vm = CreatePollViewModel(
          targetType: targetType,
          targetId: targetId,
          pollId: pollId,
          pollRepository: context.read<PollRepository>(),
          mediaRepository: context.read<MediaRepository>(),
          imagePicker: context.read<ImagePickerService>(),
        );
        vm.loadForEdit();
        return vm;
      },
      child: const _CreatePollView(),
    );
  }
}

class _CreatePollView extends StatelessWidget {
  const _CreatePollView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreatePollViewModel>();
    return AppScaffold(
      title: vm.isEditing ? 'Edit poll' : 'Create poll',
      body: vm.isLoading
          ? const LoadingState()
          : vm.loadError != null
              ? ErrorState(title: 'Cannot edit this poll', message: vm.loadError)
              : const _Form(),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  Future<void> _pickImage({required bool main, int? optionIndex}) async {
    final vm = context.read<CreatePollViewModel>();
    final hasImage = main ? vm.mainImage != null : vm.options[optionIndex!].image != null;
    final choice = await showImagePickerSheet(context, allowRemove: hasImage);
    if (!mounted || choice == null) return;
    if (choice == ImagePickChoice.remove) {
      if (main) {
        vm.removeMainImage();
      } else {
        vm.removeOptionImage(optionIndex!);
      }
      return;
    }
    final source = choice == ImagePickChoice.camera ? ImagePickSource.camera : ImagePickSource.gallery;
    if (main) {
      await vm.pickMainImage(source);
    } else {
      await vm.pickOptionImage(optionIndex!, source);
    }
    if (!mounted) return;
    final message = vm.imageMessage;
    if (message != null) AppSnackbar.error(context, message);
  }

  Future<void> _pickClosing() async {
    final vm = context.read<CreatePollViewModel>();
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: vm.closesAt.isBefore(firstDate) ? firstDate : vm.closesAt,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(vm.closesAt),
    );
    if (time == null) return;
    vm.setClosesAt(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _review() async {
    final vm = context.read<CreatePollViewModel>();
    if (!vm.validate()) {
      AppSnackbar.error(context, 'Please fix the highlighted fields');
      return;
    }
    final isPaid = vm.voteType == VoteType.paid;
    final preview = isPaid ? await vm.loadPreview() : null;
    if (!mounted) return;
    if (isPaid && preview == null) {
      AppSnackbar.error(context, vm.errorMessage ?? 'Could not load the fees');
      return;
    }
    final confirmed = await showAppBottomSheet<bool>(
      context,
      title: vm.isEditing ? 'Save these changes?' : 'Ready to publish?',
      builder: (sheetContext) => PollPublishSummary(
        question: vm.questionController.text.trim(),
        optionCount: vm.options.where((o) => o.text.isNotEmpty).length,
        closesAt: vm.closesAt,
        votesPerUser: vm.votesPerUser,
        preview: preview,
        confirmLabel: vm.isEditing ? 'Save changes' : 'Publish poll',
        onConfirm: () => Navigator.of(sheetContext).pop(true),
        onCancel: () => Navigator.of(sheetContext).pop(false),
      ),
    );
    if (confirmed != true || !mounted) return;
    final poll = await vm.publish();
    if (!mounted) return;
    if (poll == null) {
      AppSnackbar.error(context, vm.errorMessage ?? 'Could not publish the poll');
      return;
    }
    context.pop(poll);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreatePollViewModel>();
    final isPaid = vm.voteType == VoteType.paid;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppTextField(
            controller: vm.questionController,
            label: 'Poll question',
            hint: 'What do you want to ask?',
            errorText: vm.errorFor(CreatePollField.question),
            maxLength: CreatePollViewModel.maxQuestionLength,
            minLines: 2,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: vm.descriptionController,
            label: 'Description (optional)',
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Picture (optional)', style: context.text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          ImagePreview(
            url: vm.mainImage?.url,
            localPath: vm.mainImage?.localPath,
            emptyLabel: 'Add a picture',
            onTapEmpty: () => _pickImage(main: true),
            onReplace: () => _pickImage(main: true),
            onRemove: vm.removeMainImage,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Answers', style: context.text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < vm.options.length; i++) ...<Widget>[
            _OptionRow(
              key: vm.options[i].key,
              index: i,
              state: vm.options[i],
              canRemove: vm.options.length > CreatePollViewModel.minOptions,
              onPickImage: () => _pickImage(main: false, optionIndex: i),
              onRemove: () => vm.removeOption(i),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (vm.errorFor(CreatePollField.options) != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                vm.errorFor(CreatePollField.options)!,
                style: context.text.bodyMedium?.copyWith(color: context.colors.error),
              ),
            ),
          if (vm.options.length < CreatePollViewModel.maxOptions)
            SecondaryButton(
              label: 'Add answer',
              icon: Icons.add_rounded,
              expanded: false,
              compact: true,
              onPressed: vm.addOption,
            ),
          const SizedBox(height: AppSpacing.lg),
          SettingsTile.toggle(
            title: 'Allow several answers',
            subtitle: 'People can pick more than one',
            icon: Icons.checklist_rounded,
            value: vm.allowsMultiple,
            onChanged: vm.setAllowsMultiple,
          ),
          SettingsTile.navigation(
            title: 'Closes',
            subtitle: '${formatEventDate(vm.closesAt)} · ${formatTime(vm.closesAt)}',
            icon: Icons.schedule_rounded,
            onTap: _pickClosing,
          ),
          if (vm.errorFor(CreatePollField.closing) != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                vm.errorFor(CreatePollField.closing)!,
                style: context.text.bodyMedium?.copyWith(color: context.colors.error),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text('Voting', style: context.text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<VoteType>(
              segments: const <ButtonSegment<VoteType>>[
                ButtonSegment<VoteType>(value: VoteType.free, label: Text('Free voting')),
                ButtonSegment<VoteType>(value: VoteType.paid, label: Text('Paid voting')),
              ],
              selected: <VoteType>{vm.voteType},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => vm.setVoteType(selection.first),
            ),
          ),
          if (isPaid) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const TestModeBadge(),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: vm.priceController,
              label: 'Price per vote',
              prefixIcon: Icons.payments_outlined,
              helperText: 'In naira, from ₦50 to ₦100,000',
              errorText: vm.errorFor(CreatePollField.price),
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'A Colabo fee is taken from each vote. You will see the exact amounts '
              'before you publish. Earnings go to your personal Colabo wallet.',
              style: context.text.bodySmall?.copyWith(color: context.muted),
            ),
          ],
          if (isPaid || vm.allowsMultiple) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _Stepper(
              label: 'Votes per person',
              value: vm.votesPerUser,
              min: 1,
              max: CreatePollViewModel.maxVotesPerUser,
              onChanged: vm.setVotesPerUser,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: vm.isEditing ? 'Review changes' : 'Review and publish',
            isLoading: vm.isSubmitting,
            onPressed: _review,
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.index,
    required this.state,
    required this.canRemove,
    required this.onPickImage,
    required this.onRemove,
    super.key,
  });

  final int index;
  final PollOptionDraftState state;
  final bool canRemove;
  final VoidCallback onPickImage;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final image = state.image;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (image != null) ...<Widget>[
          GestureDetector(
            onTap: onPickImage,
            child: AppImage(
              url: image.url,
              localPath: image.localPath,
              width: 52,
              height: 52,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: AppTextField(
            controller: state.controller,
            label: 'Answer ${index + 1}',
            textCapitalization: TextCapitalization.sentences,
          ),
        ),
        IconActionButton(
          icon: Icons.add_photo_alternate_outlined,
          tooltip: 'Add a picture to answer ${index + 1}',
          onPressed: onPickImage,
        ),
        if (canRemove)
          IconActionButton(
            icon: Icons.close_rounded,
            tooltip: 'Remove answer ${index + 1}',
            onPressed: onRemove,
          ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: context.text.bodyLarge)),
        IconActionButton(
          icon: Icons.remove_circle_outline_rounded,
          tooltip: 'Fewer votes',
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 32,
          child: Text('$value', textAlign: TextAlign.center, style: context.text.titleMedium),
        ),
        IconActionButton(
          icon: Icons.add_circle_outline_rounded,
          tooltip: 'More votes',
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}
