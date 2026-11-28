import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/image_source.dart';
import 'package:collabo/core/utils/text_utils.dart';
import 'package:flutter/material.dart';

/// A group's picture, as a rounded square. Shows initials when there is no picture.
class GroupAvatar extends StatelessWidget {
  const GroupAvatar({
    super.key,
    this.imageUrl,
    this.localPath,
    this.name = '',
    this.size = 48,
    this.onTap,
  });

  final String? imageUrl;
  final String? localPath;
  final String name;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = imageProviderFor(url: imageUrl, localPath: localPath);
    final fontSize = size * 0.38 < 12 ? 12.0 : size * 0.38;

    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(size * 0.3),
        image: image == null
            ? null
            : DecorationImage(
                image: image,
                fit: BoxFit.cover,
                onError: (error, stackTrace) {},
              ),
      ),
      child: image != null
          ? null
          : name.isEmpty
              ? Icon(Icons.groups_rounded, size: size * 0.5, color: colors.onSurface)
              : Text(
                  initialsOf(name),
                  style: context.text.labelLarge?.copyWith(
                    fontSize: fontSize,
                    color: colors.onSurface,
                  ),
                ),
    );

    return Semantics(
      label: name.isEmpty ? 'Group picture' : name,
      image: true,
      button: onTap != null,
      child: onTap == null
          ? avatar
          : GestureDetector(onTap: onTap, child: avatar),
    );
  }
}
