/// A reference to an image, video or file.
///
/// A file picked on the device has [localPath] and no [url]. It is NOT
/// uploaded until the backend returns a [url]. [localPath] is never sent in JSON.
class MediaFile {
  const MediaFile({
    this.url,
    this.localPath,
    this.mimeType,
    this.name,
    this.sizeBytes,
    this.width,
    this.height,
  });

  factory MediaFile.fromJson(Map<String, dynamic> json) {
    return MediaFile(
      url: json['url'] as String?,
      mimeType: json['mime_type'] as String?,
      name: json['name'] as String?,
      sizeBytes: json['size_bytes'] as int?,
      width: json['width'] as int?,
      height: json['height'] as int?,
    );
  }

  final String? url;
  final String? localPath;
  final String? mimeType;
  final String? name;
  final int? sizeBytes;
  final int? width;
  final int? height;

  bool get isLocalOnly => url == null && localPath != null;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'url': url,
      'mime_type': mimeType,
      'name': name,
      'size_bytes': sizeBytes,
      'width': width,
      'height': height,
    };
  }

  MediaFile copyWith({
    String? url,
    String? localPath,
    String? mimeType,
    String? name,
    int? sizeBytes,
    int? width,
    int? height,
  }) {
    return MediaFile(
      url: url ?? this.url,
      localPath: localPath ?? this.localPath,
      mimeType: mimeType ?? this.mimeType,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}
