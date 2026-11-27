/// Account-wide notification preferences. Per-group settings live on Group.
class NotificationSettings {
  const NotificationSettings({
    required this.groupEnabled,
    required this.spaceEnabled,
    required this.pollEnabled,
    required this.eventEnabled,
    required this.walletEnabled,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      groupEnabled: json['group_enabled'] as bool,
      spaceEnabled: json['space_enabled'] as bool,
      pollEnabled: json['poll_enabled'] as bool,
      eventEnabled: json['event_enabled'] as bool,
      walletEnabled: json['wallet_enabled'] as bool,
    );
  }

  final bool groupEnabled;
  final bool spaceEnabled;
  final bool pollEnabled;
  final bool eventEnabled;
  final bool walletEnabled;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'group_enabled': groupEnabled,
      'space_enabled': spaceEnabled,
      'poll_enabled': pollEnabled,
      'event_enabled': eventEnabled,
      'wallet_enabled': walletEnabled,
    };
  }

  NotificationSettings copyWith({
    bool? groupEnabled,
    bool? spaceEnabled,
    bool? pollEnabled,
    bool? eventEnabled,
    bool? walletEnabled,
  }) {
    return NotificationSettings(
      groupEnabled: groupEnabled ?? this.groupEnabled,
      spaceEnabled: spaceEnabled ?? this.spaceEnabled,
      pollEnabled: pollEnabled ?? this.pollEnabled,
      eventEnabled: eventEnabled ?? this.eventEnabled,
      walletEnabled: walletEnabled ?? this.walletEnabled,
    );
  }
}
