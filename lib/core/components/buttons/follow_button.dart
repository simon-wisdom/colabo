import 'package:collabo/core/components/buttons/primary_button.dart';
import 'package:collabo/core/components/buttons/secondary_button.dart';
import 'package:flutter/material.dart';

/// Follow / Following toggle used on people and Space cards.
class FollowButton extends StatelessWidget {
  const FollowButton({
    required this.isFollowing,
    required this.onPressed,
    super.key,
    this.expanded = false,
    this.compact = true,
  });

  final bool isFollowing;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return isFollowing
        ? SecondaryButton(
            label: 'Following',
            onPressed: onPressed,
            expanded: expanded,
            compact: compact,
          )
        : PrimaryButton(
            label: 'Follow',
            onPressed: onPressed,
            expanded: expanded,
            compact: compact,
          );
  }
}
