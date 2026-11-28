import 'package:collabo/core/components/buttons/follow_button.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/number_format.dart';
import 'package:flutter/material.dart';

/// A Space preview: cover, name, category, followers and a follow button.
class SpaceCard extends StatelessWidget {
  const SpaceCard({
    required this.name,
    required this.followerCount,
    super.key,
    this.coverUrl,
    this.category,
    this.isFollowing = false,
    this.onTap,
    this.onFollowToggle,
    this.width,
  });

  final String name;
  final int followerCount;
  final String? coverUrl;
  final String? category;
  final bool isFollowing;
  final VoidCallback? onTap;

  /// When null the follow button is hidden.
  final VoidCallback? onFollowToggle;

  /// Fixed width for horizontal carousels.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (category != null) category!,
      '${formatCount(followerCount)} followers',
    ].join(' · ');

    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AppImage(url: coverUrl, placeholderIcon: Icons.explore_outlined),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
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
                          const SizedBox(height: 2),
                          Text(
                            details,
                            style: context.text.bodySmall?.copyWith(color: context.muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (onFollowToggle != null) ...<Widget>[
                      const SizedBox(width: AppSpacing.sm),
                      FollowButton(isFollowing: isFollowing, onPressed: onFollowToggle),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
