import 'package:collabo/core/components/buttons/icon_action_button.dart';
import 'package:collabo/core/components/media/app_image.dart';
import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/image_source.dart';
import 'package:flutter/material.dart';

/// Shows a selected or uploaded image with replace and remove buttons, or an
/// empty box to add one. A picked image is a preview only until the backend
/// returns a url.
class ImagePreview extends StatelessWidget {
  const ImagePreview({
    super.key,
    this.url,
    this.localPath,
    this.aspectRatio = 16 / 9,
    this.onTapEmpty,
    this.onReplace,
    this.onRemove,
    this.emptyLabel = 'Add a photo',
  });

  final String? url;
  final String? localPath;
  final double aspectRatio;
  final VoidCallback? onTapEmpty;
  final VoidCallback? onReplace;
  final VoidCallback? onRemove;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasImage = imageProviderFor(url: url, localPath: localPath) != null;
    final radius = BorderRadius.circular(AppRadius.lg);

    if (!hasImage) {
      return AspectRatio(
        aspectRatio: aspectRatio,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: colors.outline),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTapEmpty,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.add_photo_alternate_outlined, size: 32, color: colors.primary),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  emptyLabel,
                  style: context.text.bodyMedium?.copyWith(color: context.muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          AppImage(url: url, localPath: localPath, borderRadius: radius),
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Row(
              children: <Widget>[
                if (onReplace != null)
                  IconActionButton(
                    icon: Icons.edit_outlined,
                    tooltip: 'Replace photo',
                    onPressed: onReplace,
                    size: 36,
                    isFilled: true,
                  ),
                if (onRemove != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  IconActionButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Remove photo',
                    onPressed: onRemove,
                    size: 36,
                    isFilled: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
