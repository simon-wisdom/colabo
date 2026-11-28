import 'package:collabo/core/components/avatars/profile_avatar.dart';
import 'package:collabo/core/components/buttons/follow_button.dart';
import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/chips/interest_chip.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';

/// A person in Meet People and search. Never shows a phone number.
/// Actions: Follow, Add to Group, and tap to view the profile.
class PersonCard extends StatelessWidget {
  const PersonCard({
    required this.name,
    required this.username,
    super.key,
    this.imageUrl,
    this.bio,
    this.interests = const <String>[],
    this.isFollowing = false,
    this.onTap,
    this.onFollowToggle,
    this.onAddToGroup,
  });

  final String name;
  final String username;
  final String? imageUrl;
  final String? bio;
  final List<String> interests;
  final bool isFollowing;
  final VoidCallback? onTap;
  final VoidCallback? onFollowToggle;
  final VoidCallback? onAddToGroup;

  @override
  Widget build(BuildContext context) {
    final hasActions = onFollowToggle != null || onAddToGroup != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  ProfileAvatar(name: name, imageUrl: imageUrl, size: 56),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          style: context.text.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '@$username',
                          style: context.text.bodySmall?.copyWith(color: context.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bio != null && bio!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(bio!, style: context.text.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (interests.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    for (final interest in interests.take(3)) InterestChip(label: interest),
                  ],
                ),
              ],
              if (hasActions) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    if (onFollowToggle != null)
                      Expanded(
                        child: FollowButton(
                          isFollowing: isFollowing,
                          onPressed: onFollowToggle,
                          expanded: true,
                        ),
                      ),
                    if (onFollowToggle != null && onAddToGroup != null)
                      const SizedBox(width: AppSpacing.sm),
                    if (onAddToGroup != null)
                      IconActionButton(
                        icon: Icons.group_add_outlined,
                        tooltip: 'Add to group',
                        onPressed: onAddToGroup,
                        isFilled: true,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
