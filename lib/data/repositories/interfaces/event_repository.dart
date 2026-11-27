import 'package:collabo/core/models/media_file.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/event.dart';
import 'package:collabo/data/models/paged.dart';

/// Group events and RSVPs.
///
/// Implementations throw ApiException (section B) on failure.
abstract class EventRepository {
  /// One event.
  Future<Event> getEvent(String eventId);

  /// Events of a group.
  Future<Paged<Event>> getGroupEvents(String groupId, {String? cursor});

  /// Upcoming events for the user groups (Home).
  Future<List<Event>> getUpcomingEvents({int limit = 10});

  /// Creates an event. Cover must already be uploaded.
  Future<Event> createEvent({required String groupId, required String title, String? description, required DateTime startsAt, DateTime? endsAt, String? locationText, String? meetingLink, int? attendanceLimit, MediaFile? cover});

  /// Edits an event (creator).
  Future<Event> updateEvent(String eventId, {String? title, String? description, DateTime? startsAt, DateTime? endsAt, String? locationText, String? meetingLink, int? attendanceLimit, MediaFile? cover});

  /// Sets the user RSVP.
  Future<Event> setRsvp({required String eventId, required RsvpStatus status});
}
