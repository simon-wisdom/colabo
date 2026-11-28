import 'package:collabo/app/theme/app_colors.dart';
import 'package:collabo/core/components/avatars/group_avatar.dart';
import 'package:collabo/core/components/avatars/profile_avatar.dart';
import 'package:collabo/core/components/buttons/follow_button.dart';
import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:collabo/core/components/cards/event_card.dart';
import 'package:collabo/core/components/cards/group_tile.dart';
import 'package:collabo/core/components/cards/person_card.dart';
import 'package:collabo/core/components/cards/poll_card.dart';
import 'package:collabo/core/components/cards/poll_option_bar.dart';
import 'package:collabo/core/components/cards/space_card.dart';
import 'package:collabo/core/components/chat/message_bubble.dart';
import 'package:collabo/core/components/chips/interest_chip.dart';
import 'package:collabo/core/components/feedback/app_bottom_sheet.dart';
import 'package:collabo/core/components/feedback/app_dialog.dart';
import 'package:collabo/core/components/feedback/app_snackbar.dart';
import 'package:collabo/core/components/indicators/countdown_timer.dart';
import 'package:collabo/core/components/indicators/notification_badge.dart';
import 'package:collabo/core/components/indicators/progress_bar.dart';
import 'package:collabo/core/components/indicators/streak_indicator.dart';
import 'package:collabo/core/components/inputs/app_text_field.dart';
import 'package:collabo/core/components/inputs/otp_input.dart';
import 'package:collabo/core/components/inputs/search_field.dart';
import 'package:collabo/core/components/layout/app_scaffold.dart';
import 'package:collabo/core/components/layout/bottom_nav_bar.dart';
import 'package:collabo/core/components/layout/section_header.dart';
import 'package:collabo/core/components/layout/settings_tile.dart';
import 'package:collabo/core/components/media/image_picker_sheet.dart';
import 'package:collabo/core/components/media/image_preview.dart';
import 'package:collabo/core/components/money/fee_summary.dart';
import 'package:collabo/core/components/money/money_text.dart';
import 'package:collabo/core/components/money/test_mode_badge.dart';
import 'package:collabo/core/components/states/async_state_view.dart';
import 'package:collabo/core/components/states/empty_state.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/models/money.dart';
import 'package:collabo/core/result/async_state.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// TEMPORARY developer screen. Shows every shared component with sample props
/// so the design can be checked on the emulator. It is not part of the product
/// navigation and is removed before release.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({required this.themeMode, super.key});

  final ValueNotifier<ThemeMode> themeMode;

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  static const List<AppNavItem> _navItems = <AppNavItem>[
    AppNavItem(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    AppNavItem(label: 'Spaces', icon: Icons.explore_outlined, selectedIcon: Icons.explore_rounded),
    AppNavItem(
      label: 'Groups',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
      badgeCount: 3,
    ),
    AppNavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    AppNavItem(label: 'Profile', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

  int _tab = 0;
  bool _following = false;
  bool _streaksOn = true;
  bool _toggleTile = true;
  int _selectedOption = 0;
  int _asyncIndex = 3;
  EventRsvpOption? _rsvp;
  final Set<String> _interests = <String>{'Music'};
  late final DateTime _now = DateTime.now();

  AsyncState<List<String>> get _asyncState {
    return switch (_asyncIndex) {
      0 => const AsyncState<List<String>>.loading(),
      1 => const AsyncState<List<String>>.empty(),
      2 => const AsyncState<List<String>>.failure('No internet connection.'),
      _ => const AsyncState<List<String>>.data(<String>['Group one', 'Group two', 'Group three']),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeMode.value == ThemeMode.dark;
    return AppScaffold(
      title: 'Component gallery',
      actions: <Widget>[
        IconActionButton(
          icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          tooltip: 'Switch theme',
          onPressed: () {
            widget.themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
          },
        ),
      ],
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: _tab,
        onTap: (index) => setState(() => _tab = index),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _palette(),
            _typography(context),
            _buttons(),
            _inputs(),
            _avatars(),
            _states(),
            _cards(),
            _chat(),
            _media(),
            _feedback(),
            _indicators(),
            _money(),
            _chipsAndSettings(),
          ],
        ),
      ),
    );
  }

  Widget _palette() {
    const swatches = <(String, String, Color)>[
      ('Midnight', '#111426', AppColors.midnight),
      ('Electric Purple', '#8157FF', AppColors.electricPurple),
      ('Neon Cyan', '#22D3EE', AppColors.neonCyan),
      ('Lime', '#B7F34A', AppColors.lime),
      ('Surface', '#20243A', AppColors.surface),
      ('Cloud White', '#F4F5FA', AppColors.cloudWhite),
    ];
    return _Section(
      title: 'Colours',
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final swatch in swatches)
              Container(
                width: 104,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: swatch.$3,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: context.colors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      swatch.$1,
                      style: context.text.labelMedium?.copyWith(color: _on(swatch.$3)),
                    ),
                    Text(
                      swatch.$2,
                      style: context.text.bodySmall?.copyWith(color: _on(swatch.$3)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Color _on(Color color) {
    return ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? AppColors.cloudWhite
        : AppColors.midnight;
  }

  Widget _typography(BuildContext context) {
    final t = context.text;
    return _Section(
      title: 'Typography (Inter)',
      children: <Widget>[
        Text('Display small', style: t.displaySmall),
        Text('Headline medium', style: t.headlineMedium),
        Text('Title large', style: t.titleLarge),
        Text('Title medium', style: t.titleMedium),
        Text('Body large: the quick brown fox', style: t.bodyLarge),
        Text('Body medium: the quick brown fox', style: t.bodyMedium),
        Text('Body small: the quick brown fox', style: t.bodySmall),
        Text('Label large', style: t.labelLarge),
      ],
    );
  }

  Widget _buttons() {
    return _Section(
      title: 'Buttons',
      children: <Widget>[
        PrimaryButton(label: 'Continue', onPressed: () {}),
        PrimaryButton(label: 'Create group', icon: Icons.add_rounded, onPressed: () {}),
        PrimaryButton(label: 'Loading', isLoading: true, onPressed: () {}),
        PrimaryButton(label: 'Disabled', isDisabled: true, onPressed: () {}),
        SecondaryButton(label: 'Skip for now', onPressed: () {}),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            PrimaryButton(label: 'Compact', expanded: false, compact: true, onPressed: () {}),
            SecondaryButton(label: 'Compact', expanded: false, compact: true, onPressed: () {}),
            FollowButton(
              isFollowing: _following,
              onPressed: () => setState(() => _following = !_following),
            ),
            IconActionButton(icon: Icons.add_rounded, tooltip: 'Add', onPressed: () {}),
            IconActionButton(
              icon: Icons.notifications_outlined,
              tooltip: 'Notifications',
              isFilled: true,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _inputs() {
    return _Section(
      title: 'Inputs',
      children: <Widget>[
        const AppTextField(label: 'Display name', hint: 'How should people see you?'),
        const AppTextField(
          label: 'Username',
          prefixIcon: Icons.alternate_email_rounded,
          errorText: 'That username is taken',
        ),
        const AppTextField(
          label: 'Bio',
          helperText: 'Tell people about yourself',
          maxLines: 3,
          maxLength: 160,
        ),
        const SearchField(hint: 'Search people, groups and spaces'),
        OtpInput(autofocus: false, onCompleted: (code) {}),
        const OtpInput(autofocus: false, hasError: true),
      ],
    );
  }

  Widget _avatars() {
    return _Section(
      title: 'Avatars',
      children: <Widget>[
        const Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            ProfileAvatar(name: 'Simon Ogar', size: 32),
            ProfileAvatar(name: 'Ada Lovelace'),
            ProfileAvatar(name: 'Grace Hopper', size: 64, isOnline: true),
            GroupAvatar(name: 'Campus Friends', size: 40),
            GroupAvatar(name: 'Weekend Plans'),
            GroupAvatar(size: 64),
          ],
        ),
      ],
    );
  }

  Widget _states() {
    const labels = <String>['Loading', 'Empty', 'Error', 'Data'];
    return _Section(
      title: 'Screen states',
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          children: <Widget>[
            for (var i = 0; i < labels.length; i++)
              ChoiceChip(
                label: Text(labels[i]),
                selected: _asyncIndex == i,
                showCheckmark: false,
                onSelected: (_) => setState(() => _asyncIndex = i),
              ),
          ],
        ),
        Container(
          height: 260,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: AsyncStateView<List<String>>(
            state: _asyncState,
            onRetry: () => setState(() => _asyncIndex = 0),
            empty: const EmptyState(
              title: 'No groups yet',
              message: 'Join a group to start chatting.',
              icon: Icons.groups_outlined,
            ),
            builder: (context, items) => ListView(
              children: <Widget>[
                for (final item in items) GroupTile(name: item, memberCount: 120),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _cards() {
    return _Section(
      title: 'Cards',
      children: <Widget>[
        const SectionHeader(title: 'Groups', actionLabel: 'See all', onAction: _noop, padding: EdgeInsets.zero),
        const GroupTile(
          name: 'Campus Friends',
          memberCount: 1204,
          streakCount: 12,
          subtitle: 'Active now',
        ),
        const GroupTile(name: 'Study Circle', memberCount: 48, isPrivate: true),
        SpaceCard(
          name: 'Tech Talk Nigeria',
          category: 'Technology',
          followerCount: 15300,
          isFollowing: _following,
          onFollowToggle: () => setState(() => _following = !_following),
        ),
        PersonCard(
          name: 'Ada Lovelace',
          username: 'ada',
          bio: 'Maths, music and long walks.',
          interests: const <String>['Music', 'Coding', 'Travel'],
          isFollowing: _following,
          onFollowToggle: () => setState(() => _following = !_following),
          onAddToGroup: () {},
        ),
        EventCard(
          title: 'Game night',
          startsAt: _now.add(const Duration(days: 2, hours: 3)),
          locationText: 'Student centre, Hall B',
          goingCount: 42,
          selectedRsvp: _rsvp,
          onRsvp: (option) => setState(() => _rsvp = option),
        ),
        PollCard(
          question: 'Who should win the campus talent competition?',
          totalVotes: 1280,
          isPaid: true,
          pricePerVote: const Money(10000),
          closesAt: _now.add(const Duration(days: 2)),
          hasVoted: true,
        ),
        const PollCard(question: 'Best jollof in town?', totalVotes: 87, isClosed: true),
        for (var i = 0; i < 3; i++)
          PollOptionBar(
            text: <String>['Option A', 'Option B', 'Option C'][i],
            percentage: <double>[55, 30, 15][i],
            voteCount: <int>[704, 384, 192][i],
            isSelected: _selectedOption == i,
            onTap: () => setState(() => _selectedOption = i),
          ),
      ],
    );
  }

  Widget _chat() {
    return _Section(
      title: 'Chat',
      children: <Widget>[
        MessageBubble(
          isMine: false,
          senderName: 'Ada',
          time: _now,
          text: 'Are we still meeting tonight? @simon',
          reactions: const <BubbleReaction>[
            BubbleReaction(emoji: '👍', count: 3, reactedByMe: true),
            BubbleReaction(emoji: '😂', count: 1),
          ],
        ),
        MessageBubble(
          isMine: true,
          time: _now,
          text: 'Yes, 7pm at the usual place.',
          replyToSender: 'Ada',
          replyToText: 'Are we still meeting tonight?',
        ),
        MessageBubble(
          isMine: false,
          senderName: 'Grace',
          time: _now,
          attachments: const <BubbleAttachment>[
            BubbleAttachment(kind: BubbleAttachmentKind.image),
            BubbleAttachment(kind: BubbleAttachmentKind.file, name: 'schedule.pdf'),
          ],
        ),
      ],
    );
  }

  Widget _media() {
    return _Section(
      title: 'Media',
      children: <Widget>[
        ImagePreview(
          emptyLabel: 'Add a cover photo',
          onTapEmpty: () async {
            final choice = await showImagePickerSheet(context, allowRemove: true);
            if (!mounted || choice == null) return;
            AppSnackbar.info(context, 'You chose: ${choice.name}');
          },
        ),
      ],
    );
  }

  Widget _feedback() {
    return _Section(
      title: 'Dialogs, sheets and messages',
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            SecondaryButton(
              label: 'Confirm dialog',
              expanded: false,
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Leave group?',
                  message: 'You can join again later.',
                  confirmLabel: 'Leave',
                  isDestructive: true,
                );
                if (!mounted) return;
                AppSnackbar.info(context, confirmed ? 'Confirmed' : 'Cancelled');
              },
            ),
            SecondaryButton(
              label: 'Info dialog',
              expanded: false,
              onPressed: () => showInfoDialog(
                context,
                title: 'Heads up',
                message: 'This is an information dialog.',
              ),
            ),
            SecondaryButton(
              label: 'Bottom sheet',
              expanded: false,
              onPressed: () => showAppBottomSheet<void>(
                context,
                title: 'Sort by',
                builder: (_) => const Column(
                  children: <Widget>[
                    ListTile(title: Text('Newest')),
                    ListTile(title: Text('Most popular')),
                  ],
                ),
              ),
            ),
            SecondaryButton(
              label: 'Success',
              expanded: false,
              onPressed: () => AppSnackbar.success(context, 'Group created'),
            ),
            SecondaryButton(
              label: 'Error',
              expanded: false,
              onPressed: () => AppSnackbar.error(context, 'Could not send the message'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _indicators() {
    return _Section(
      title: 'Indicators',
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            StreakIndicator(count: 12, isActive: _streaksOn),
            const StreakIndicator(count: 3, compact: true),
            const NotificationBadge(count: 5, child: Icon(Icons.notifications_outlined, size: 28)),
            const NotificationBadge(count: 120, child: Icon(Icons.chat_bubble_outline, size: 28)),
            const NotificationBadge(count: 0, showDot: true, child: Icon(Icons.mail_outline, size: 28)),
          ],
        ),
        const AppProgressBar(value: 0.65, label: 'Raised', valueLabel: '65%'),
        AppProgressBar(
          value: 0.3,
          label: 'Savings goal',
          valueLabel: '30%',
          color: context.success,
        ),
        Row(
          children: <Widget>[
            Text('Starts in ', style: context.text.bodyMedium),
            CountdownTimer(target: _now.add(const Duration(days: 1, hours: 4))),
          ],
        ),
      ],
    );
  }

  Widget _money() {
    return _Section(
      title: 'Money',
      children: <Widget>[
        const TestModeBadge(visible: true),
        const Wrap(
          spacing: AppSpacing.lg,
          children: <Widget>[
            MoneyText(Money(150050)),
            MoneyText(Money(10000), showPlus: true),
            MoneyText(Money(0)),
          ],
        ),
        const FeeSummary(
          price: Money(10000),
          fee: Money(1000),
          total: Money(11000),
          priceLabel: 'Price per vote',
          quantity: 1,
        ),
      ],
    );
  }

  Widget _chipsAndSettings() {
    const all = <String>['Music', 'Coding', 'Travel', 'Football'];
    return _Section(
      title: 'Chips and settings',
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final interest in all)
              InterestChip(
                label: interest,
                selected: _interests.contains(interest),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _interests.add(interest);
                  } else {
                    _interests.remove(interest);
                  }
                }),
              ),
            const InterestChip(label: 'Read only'),
            InterestChip(label: 'Removable', onDeleted: () {}),
          ],
        ),
        SettingsTile.navigation(
          title: 'Privacy settings',
          subtitle: 'Who can find you',
          icon: Icons.lock_outline_rounded,
          onTap: () {},
        ),
        SettingsTile.toggle(
          title: 'Group streaks',
          subtitle: 'Show the flame in the chat header',
          icon: Icons.local_fire_department_outlined,
          value: _toggleTile,
          onChanged: (value) => setState(() {
            _toggleTile = value;
            _streaksOn = value;
          }),
        ),
        SettingsTile.navigation(
          title: 'Delete account',
          icon: Icons.delete_outline_rounded,
          isDestructive: true,
          onTap: () {},
        ),
      ],
    );
  }
}

void _noop() {}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (final child in children) ...<Widget>[
            child,
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
