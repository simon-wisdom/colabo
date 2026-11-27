import 'package:collabo/core/models/media_file.dart';

/// One answer option. Counts and percentages come from the server.
class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    this.image,
    required this.voteCount,
    required this.votePercentage,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id'] as String,
      text: json['text'] as String,
      image: json['image'] == null ? null : MediaFile.fromJson(json['image'] as Map<String, dynamic>),
      voteCount: json['vote_count'] as int,
      votePercentage: (json['vote_percentage'] as num).toDouble(),
    );
  }

  final String id;
  final String text;
  final MediaFile? image;
  final int voteCount;
  final double votePercentage;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'image': image?.toJson(),
      'vote_count': voteCount,
      'vote_percentage': votePercentage,
    };
  }

  PollOption copyWith({
    String? id,
    String? text,
    MediaFile? image,
    int? voteCount,
    double? votePercentage,
  }) {
    return PollOption(
      id: id ?? this.id,
      text: text ?? this.text,
      image: image ?? this.image,
      voteCount: voteCount ?? this.voteCount,
      votePercentage: votePercentage ?? this.votePercentage,
    );
  }
}
