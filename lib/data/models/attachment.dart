import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';

/// A file attached to a message.
class Attachment {
  const Attachment({
    required this.id,
    required this.type,
    required this.file,
    this.thumbnail,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as String,
      type: AttachmentType.fromJson(json['type'] as String),
      file: MediaFile.fromJson(json['file'] as Map<String, dynamic>),
      thumbnail: json['thumbnail'] == null ? null : MediaFile.fromJson(json['thumbnail'] as Map<String, dynamic>),
    );
  }

  final String id;
  final AttachmentType type;
  final MediaFile file;
  final MediaFile? thumbnail;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.json,
      'file': file.toJson(),
      'thumbnail': thumbnail?.toJson(),
    };
  }

  Attachment copyWith({
    String? id,
    AttachmentType? type,
    MediaFile? file,
    MediaFile? thumbnail,
  }) {
    return Attachment(
      id: id ?? this.id,
      type: type ?? this.type,
      file: file ?? this.file,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }
}
