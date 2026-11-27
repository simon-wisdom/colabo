/// Streak state for one group. Counting rules live on the server.
class GroupStreak {
  const GroupStreak({
    required this.enabled,
    required this.currentCount,
    required this.timezone,
    required this.recentActiveDays,
  });

  factory GroupStreak.fromJson(Map<String, dynamic> json) {
    return GroupStreak(
      enabled: json['enabled'] as bool,
      currentCount: json['current_count'] as int,
      timezone: json['timezone'] as String,
      recentActiveDays: (json['recent_active_days'] as List<dynamic>? ?? const <dynamic>[]).map((e) => DateTime.parse(e as String)).toList(),
    );
  }

  final bool enabled;
  final int currentCount;
  final String timezone;
  final List<DateTime> recentActiveDays;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'enabled': enabled,
      'current_count': currentCount,
      'timezone': timezone,
      'recent_active_days': recentActiveDays.map((e) => e.toIso8601String()).toList(),
    };
  }

  GroupStreak copyWith({
    bool? enabled,
    int? currentCount,
    String? timezone,
    List<DateTime>? recentActiveDays,
  }) {
    return GroupStreak(
      enabled: enabled ?? this.enabled,
      currentCount: currentCount ?? this.currentCount,
      timezone: timezone ?? this.timezone,
      recentActiveDays: recentActiveDays ?? this.recentActiveDays,
    );
  }
}
