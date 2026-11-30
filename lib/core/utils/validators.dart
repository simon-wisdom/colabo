/// Turns what the user typed into an international number, for example
/// 08012345678 becomes +2348012345678. Returns the cleaned text if it cannot.
String normalizePhone(String input) {
  var value = input.trim().replaceAll(RegExp(r'[\s\-().]'), '');
  if (value.startsWith('00')) value = '+${value.substring(2)}';
  if (value.startsWith('+')) return value;
  if (value.startsWith('234') && value.length >= 13) return '+$value';
  if (value.startsWith('0') && value.length == 11) return '+234${value.substring(1)}';
  if (RegExp(r'^\d{10}$').hasMatch(value)) return '+234$value';
  return value;
}

String? validatePhone(String? input) {
  if (input == null || input.trim().isEmpty) return 'Enter your phone number';
  final value = normalizePhone(input);
  if (!RegExp(r'^\+\d{10,15}$').hasMatch(value)) {
    return 'Enter a valid phone number';
  }
  return null;
}

/// Hides the middle of a number for display: +234******5678.
String maskPhone(String phone) {
  if (phone.length <= 8) return phone;
  final hidden = '•' * (phone.length - 8);
  return '${phone.substring(0, 4)}$hidden${phone.substring(phone.length - 4)}';
}

String? validateUsername(String? input) {
  final value = (input ?? '').trim();
  if (value.isEmpty) return 'Choose a username';
  if (value.length < 3) return 'Use at least 3 characters';
  if (value.length > 20) return 'Use at most 20 characters';
  if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(value)) {
    return 'Start with a letter. Use only letters, numbers and underscores';
  }
  return null;
}

String? validateDisplayName(String? input) {
  final value = (input ?? '').trim();
  if (value.isEmpty) return 'Enter your name';
  if (value.length < 2) return 'Use at least 2 characters';
  if (value.length > 40) return 'Use at most 40 characters';
  return null;
}
