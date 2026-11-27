import 'package:collabo/core/models/media_file.dart';

/// One option the creator enters when creating or editing a poll.
class PollOptionDraft {
  const PollOptionDraft({
    required this.text,
    this.image,
  });

  factory PollOptionDraft.fromJson(Map<String, dynamic> json) {
    return PollOptionDraft(
      text: json['text'] as String,
      image: json['image'] == null ? null : MediaFile.fromJson(json['image'] as Map<String, dynamic>),
    );
  }

  final String text;
  final MediaFile? image;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'text': text,
      'image': image?.toJson(),
    };
  }

  PollOptionDraft copyWith({
    String? text,
    MediaFile? image,
  }) {
    return PollOptionDraft(
      text: text ?? this.text,
      image: image ?? this.image,
    );
  }
}
