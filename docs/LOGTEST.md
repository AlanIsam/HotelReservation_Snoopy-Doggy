# Test Log – Serene Stay (Lab 6)

## Acceptance criteria → tests (`test/booking_form_test.dart`)

| AC | Given / When / Then | Test(s) | Result |
|----|--------------------|---------|--------|
| AC1 | Empty name, tap Book → "Guest name is required" | `AC1: empty name shows ...`, `AC1: no name error when guest name is filled` | Pass |
| AC2 | Email without "@", tap Book → "Enter a valid email" | `AC2: email without "@" ...` | Pass |
| AC3 | Check-out not after check-in, tap Book → "Check-out must be after check-in" | `AC3: check-out not after check-in ...`, `AC3: missing dates ...` | Pass |
| AC4 | All fields valid, tap Book → confirmation SnackBar | `AC4: all fields valid shows confirmation SnackBar` | Pass |

## Run – 01/12/2026 (Flutter 3.47.7, Windows)

| Command | Result |
|---------|--------|
| `dart format --output=none --set-exit-if-changed .` | No changes |
| `flutter analyze` | No issues found |
| `flutter test --coverage` | 19 / 19 passed |
| Line coverage (`coverage/lcov.info`) | 99.0 % (283 / 286), CI minimum 60 % |

Test files: `validators_test.dart` (unit, valid + invalid case for every validator),
`booking_form_test.dart` (AC1–AC4, date/time pickers, room/extras/total, radio/switch/slider),
`navigation_test.dart` (signup → login → dashboard → rooms → logout dialog).

## Mutation check (Vibe Coding Task 6, step "Fix")

Each validator was broken on purpose, `flutter test test/booking_form_test.dart` was run, then the code was restored.

| Mutation in `lib/validators.dart` | Test that failed |
|-----------------------------------|------------------|
| `!checkOut.isAfter(checkIn)` → `checkOut.isBefore(checkIn)` | AC3: check-out not after check-in shows error |
| removed the email pattern check | AC2: email without "@" shows "Enter a valid email" |
| `requiredField` always returns null | AC1: empty name shows "Guest name is required" |

After restoring: 19 / 19 passed.
