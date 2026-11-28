import 'dart:io';

import 'package:flutter/painting.dart';

/// Picks an image source. A picked local file wins over a url, so previews
/// show immediately. A local file is NOT uploaded until the backend returns a url.
ImageProvider? imageProviderFor({String? url, String? localPath}) {
  if (localPath != null && localPath.isNotEmpty) {
    return FileImage(File(localPath));
  }
  if (url != null && url.isNotEmpty) {
    return NetworkImage(url);
  }
  return null;
}
