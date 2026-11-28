import 'package:collabo/core/components/avatars/group_avatar.dart';
import 'package:collabo/core/components/indicators/streak_indicator.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter/material.dart';

/// A group in a list: picture, name, members and streak.
class GroupTile extends StatelessWidget {
  const GroupTile({
    required this.name,
    super.key,
    this.imageUrl,
    this.subtitle,
    this.memberCount,
    this.streakCount,
    this.isPrivate = false,
    this.trailing,
    this.onTap,
  });

  final String name;
  final String? imageUrl;
  final String? subtitle;
  final int? memberCount;

  /// Shown only when greater than zero.
  final int? streakCount;
  final bool isPrivate;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (memberCount != null) '${formatCount(memberCount!)} members',
      if (subtitle != null) subtitle!,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            GroupAvatar(name: name, imageUrl: imageUrl, size: 52),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          name,
                          style: context.text.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isPrivate) ...<Widget>[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(Icons.lock_outline_rounded, size: 14, color: context.muted),
                      ],
                    ],
                  ),
                  if (details.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        details,
                        style: context.text.bodySmall?.copyWith(color: context.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            if (streakCount != null && streakCount! > 0) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              StreakIndicator(count: streakCount!, compact: true),
            ],
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
