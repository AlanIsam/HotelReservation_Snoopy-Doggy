// Form validators shared by the signup, login and booking forms.
// Each returns an error message, or null when the value is valid.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? requiredField(String? value, String message) =>
    (value == null || value.trim().isEmpty) ? message : null;

String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Email is required';
  if (!_emailPattern.hasMatch(value.trim())) return 'Enter a valid email';
  return null;
}

String? validatePhone(String? value) {
  if (value == null || value.trim().isEmpty) return 'Phone is required';
  if (int.tryParse(value.trim()) == null || value.trim().length < 10) {
    return 'Enter a valid phone number';
  }
  return null;
}

String? validateGuests(String? value) {
  if ((int.tryParse(value ?? '') ?? 0) < 1) return 'At least 1 guest';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Password is required';
  if (value.length < 8) return 'Password must be at least 8 characters';
  return null;
}

String? validateConfirm(String? value, String password) =>
    value != password ? 'Passwords do not match' : null;

String? validateCheckIn(DateTime? checkIn) =>
    checkIn == null ? 'Select a check-in date' : null;

String? validateCheckOut(DateTime? checkIn, DateTime? checkOut) {
  if (checkOut == null) return 'Select a check-out date';
  if (checkIn != null && !checkOut.isAfter(checkIn)) {
    return 'Check-out must be after check-in';
  }
  return null;
}
