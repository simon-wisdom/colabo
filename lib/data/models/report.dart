import 'package:collabo/data/models/enums.dart';

/// A report sent for a user, group, space, post, poll or message.
class Report {
  const Report({
    required this.targetType,
    required this.targetId,
    required this.reason,
    this.details,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      targetType: ReportTargetType.fromJson(json['target_type'] as String),
      targetId: json['target_id'] as String,
      reason: ReportReason.fromJson(json['reason'] as String),
      details: json['details'] as String?,
    );
  }

  final ReportTargetType targetType;
  final String targetId;
  final ReportReason reason;
  final String? details;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'target_type': targetType.json,
      'target_id': targetId,
      'reason': reason.json,
      'details': details,
    };
  }

  Report copyWith({
    ReportTargetType? targetType,
    String? targetId,
    ReportReason? reason,
    String? details,
  }) {
    return Report(
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      reason: reason ?? this.reason,
      details: details ?? this.details,
    );
  }
}
