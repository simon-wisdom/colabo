import 'package:collabo/core/utils/context_extensions.dart';
import 'package:collabo/core/utils/image_source.dart';
import 'package:flutter/material.dart';

/// An image from a url or a picked local file, with a placeholder when there
/// is none or it fails to load.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.url,
    this.localPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.image_outlined,
    this.semanticLabel,
  });

  final String? url;
  final String? localPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final provider = imageProviderFor(url: url, localPath: localPath);
    final placeholder = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      color: colors.primary.withValues(alpha: 0.12),
      child: Icon(placeholderIcon, color: colors.onSurfaceVariant),
    );
    final Widget child = provider == null
        ? placeholder
        : Image(
            image: provider,
            width: width,
            height: height,
            fit: fit,
            semanticLabel: semanticLabel,
            errorBuilder: (context, error, stackTrace) => placeholder,
          );
    return borderRadius == null
        ? child
        : ClipRRect(borderRadius: borderRadius!, child: child);
  }
}
