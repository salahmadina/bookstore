// Input validation. Each function returns an error text, or null if OK.

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter your name';
  return null;
}

// Simple email check: text@text.text (no spaces)
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Enter your email';
  if (!_emailPattern.hasMatch(value.trim())) return 'Enter a valid email';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Enter your password';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}
