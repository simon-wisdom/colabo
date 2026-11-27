/// Reactions of one emoji on a message or post.
class Reaction {
  const Reaction({
    required this.emoji,
    required this.count,
    required this.reactedByMe,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      emoji: json['emoji'] as String,
      count: json['count'] as int,
      reactedByMe: json['reacted_by_me'] as bool,
    );
  }

  final String emoji;
  final int count;
  final bool reactedByMe;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'emoji': emoji,
      'count': count,
      'reacted_by_me': reactedByMe,
    };
  }

  Reaction copyWith({
    String? emoji,
    int? count,
    bool? reactedByMe,
  }) {
    return Reaction(
      emoji: emoji ?? this.emoji,
      count: count ?? this.count,
      reactedByMe: reactedByMe ?? this.reactedByMe,
    );
  }
}
