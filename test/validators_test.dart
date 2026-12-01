import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  test('required field', () {
    expect(requiredField('  ', 'Required'), 'Required');
    expect(requiredField(null, 'Required'), 'Required');
    expect(requiredField('Aminah', 'Required'), isNull);
  });

  test('email', () {
    expect(validateEmail(''), 'Email is required');
    expect(validateEmail('aminah.example.com'), 'Enter a valid email');
    expect(validateEmail('aminah@mail'), 'Enter a valid email');
    expect(validateEmail('aminah@mail.com'), isNull);
  });

  test('phone', () {
    expect(validatePhone(''), 'Phone is required');
    expect(validatePhone('01234'), 'Enter a valid phone number');
    expect(validatePhone('01234abcde'), 'Enter a valid phone number');
    expect(validatePhone('0123456789'), isNull);
  });

  test('guests', () {
    expect(validateGuests('0'), 'At least 1 guest');
    expect(validateGuests('abc'), 'At least 1 guest');
    expect(validateGuests('2'), isNull);
  });

  test('password and confirm', () {
    expect(validatePassword(''), 'Password is required');
    expect(validatePassword('short'), 'Password must be at least 8 characters');
    expect(validatePassword('longenough'), isNull);
    expect(validateConfirm('abc', 'abcd'), 'Passwords do not match');
    expect(validateConfirm('abcd', 'abcd'), isNull);
  });

  test('check-in and check-out', () {
    final day = DateTime(2026, 12, 10);
    expect(validateCheckIn(null), 'Select a check-in date');
    expect(validateCheckIn(day), isNull);
    expect(validateCheckOut(day, null), 'Select a check-out date');
    expect(validateCheckOut(day, day), 'Check-out must be after check-in');
    expect(
      validateCheckOut(day, day.subtract(const Duration(days: 1))),
      'Check-out must be after check-in',
    );
    expect(validateCheckOut(day, day.add(const Duration(days: 2))), isNull);
  });
}
