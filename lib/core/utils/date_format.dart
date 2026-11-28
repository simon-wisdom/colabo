const List<String> _weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// For example: Sat, 28 Nov
String formatEventDate(DateTime date) {
  final d = date.toLocal();
  return '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
}

/// For example: 6:05 PM
String formatTime(DateTime date) {
  final d = date.toLocal();
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final suffix = d.hour >= 12 ? 'PM' : 'AM';
  return '$hour:${_two(d.minute)} $suffix';
}

/// Live countdown text: 2d 03h 14m 09s, 03h 14m 09s, 14m 09s or 9s.
String formatCountdown(Duration remaining) {
  if (remaining <= Duration.zero) return '0s';
  final days = remaining.inDays;
  final hours = remaining.inHours % 24;
  final minutes = remaining.inMinutes % 60;
  final seconds = remaining.inSeconds % 60;
  if (days > 0) return '${days}d ${_two(hours)}h ${_two(minutes)}m ${_two(seconds)}s';
  if (remaining.inHours > 0) return '${_two(hours)}h ${_two(minutes)}m ${_two(seconds)}s';
  if (remaining.inMinutes > 0) return '${_two(minutes)}m ${_two(seconds)}s';
  return '${seconds}s';
}

/// Short time left, for example 2d left, 5h left, 12m left.
String formatTimeLeft(Duration remaining) {
  if (remaining <= Duration.zero) return 'Closed';
  if (remaining.inDays >= 1) return '${remaining.inDays}d left';
  if (remaining.inHours >= 1) return '${remaining.inHours}h left';
  if (remaining.inMinutes >= 1) return '${remaining.inMinutes}m left';
  return 'Closing soon';
}
