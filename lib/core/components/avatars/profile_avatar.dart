import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/image_source.dart';
import 'package:collabo/core/utils/text_utils.dart';
import 'package:flutter/material.dart';

/// A person's picture. Shows initials when there is no picture.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.localPath,
    this.name = '',
    this.size = 44,
    this.isOnline = false,
    this.onTap,
  });

  final String? imageUrl;

  /// A picked file that is not uploaded yet (previews).
  final String? localPath;
  final String name;
  final double size;
  final bool isOnline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = imageProviderFor(url: imageUrl, localPath: localPath);
    final fontSize = size * 0.38 < 12 ? 12.0 : size * 0.38;

    Widget avatar = CircleAvatar(
      radius: size / 2,
      backgroundColor: colors.primary.withValues(alpha: 0.2),
      foregroundImage: image,
      onForegroundImageError: image == null ? null : (error, stackTrace) {},
      child: Text(
        initialsOf(name),
        style: context.text.labelLarge?.copyWith(
          fontSize: fontSize,
          color: colors.onSurface,
        ),
      ),
    );

    if (isOnline) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: context.success,
                shape: BoxShape.circle,
                border: Border.all(color: context.background, width: 2),
              ),
            ),
          ),
        ],
      );
    }

    return Semantics(
      label: name.isEmpty ? 'Profile picture' : name,
      image: true,
      button: onTap != null,
      child: onTap == null
          ? avatar
          : GestureDetector(onTap: onTap, child: avatar),
    );
  }
}
