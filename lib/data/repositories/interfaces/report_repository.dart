import 'package:collabo/data/models/report.dart';

/// Reports for users, groups, spaces, posts, polls and messages.
///
/// Implementations throw ApiException (section B) on failure.
abstract class ReportRepository {
  /// Sends a report.
  Future<void> submitReport(Report report);
}
