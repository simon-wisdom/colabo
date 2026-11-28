/// Up to two initials from a name, for avatars without a picture.
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  final letters = words.take(2).map((w) => String.fromCharCode(w.runes.first));
  return letters.join().toUpperCase();
}
