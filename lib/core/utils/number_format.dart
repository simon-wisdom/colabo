/// Short counts for display: 999, 1.2K, 15.3K, 2.5M.
String formatCount(int value) {
  if (value < 1000) return '$value';
  String trim(double v) => v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  if (value < 1000000) return '${trim(value / 1000)}K';
  return '${trim(value / 1000000)}M';
}
