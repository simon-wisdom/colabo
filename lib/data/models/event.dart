import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';

/// A group event. The countdown is derived from startsAt in the UI.
class Event {
  const Event({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.title,
    this.description,
    this.cover,
    required this.startsAt,
    this.endsAt,
    this.locationText,
    this.meetingLink,
    this.attendanceLimit,
    required this.goingCount,
    required this.maybeCount,
    required this.notGoingCount,
    this.myRsvp,
    required this.creatorId,
    required this.canEdit,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      groupName: json['group_name'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      cover: json['cover'] == null ? null : MediaFile.fromJson(json['cover'] as Map<String, dynamic>),
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] == null ? null : DateTime.parse(json['ends_at'] as String),
      locationText: json['location_text'] as String?,
      meetingLink: json['meeting_link'] as String?,
      attendanceLimit: json['attendance_limit'] as int?,
      goingCount: json['going_count'] as int,
      maybeCount: json['maybe_count'] as int,
      notGoingCount: json['not_going_count'] as int,
      myRsvp: json['my_rsvp'] == null ? null : RsvpStatus.fromJson(json['my_rsvp'] as String),
      creatorId: json['creator_id'] as String,
      canEdit: json['can_edit'] as bool,
    );
  }

  final String id;
  final String groupId;
  final String groupName;
  final String title;
  final String? description;
  final MediaFile? cover;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? locationText;
  final String? meetingLink;
  final int? attendanceLimit;
  final int goingCount;
  final int maybeCount;
  final int notGoingCount;
  final RsvpStatus? myRsvp;
  final String creatorId;
  final bool canEdit;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'group_id': groupId,
      'group_name': groupName,
      'title': title,
      'description': description,
      'cover': cover?.toJson(),
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt?.toIso8601String(),
      'location_text': locationText,
      'meeting_link': meetingLink,
      'attendance_limit': attendanceLimit,
      'going_count': goingCount,
      'maybe_count': maybeCount,
      'not_going_count': notGoingCount,
      'my_rsvp': myRsvp?.json,
      'creator_id': creatorId,
      'can_edit': canEdit,
    };
  }

  Event copyWith({
    String? id,
    String? groupId,
    String? groupName,
    String? title,
    String? description,
    MediaFile? cover,
    DateTime? startsAt,
    DateTime? endsAt,
    String? locationText,
    String? meetingLink,
    int? attendanceLimit,
    int? goingCount,
    int? maybeCount,
    int? notGoingCount,
    RsvpStatus? myRsvp,
    String? creatorId,
    bool? canEdit,
  }) {
    return Event(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      title: title ?? this.title,
      description: description ?? this.description,
      cover: cover ?? this.cover,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      locationText: locationText ?? this.locationText,
      meetingLink: meetingLink ?? this.meetingLink,
      attendanceLimit: attendanceLimit ?? this.attendanceLimit,
      goingCount: goingCount ?? this.goingCount,
      maybeCount: maybeCount ?? this.maybeCount,
      notGoingCount: notGoingCount ?? this.notGoingCount,
      myRsvp: myRsvp ?? this.myRsvp,
      creatorId: creatorId ?? this.creatorId,
      canEdit: canEdit ?? this.canEdit,
    );
  }
}
