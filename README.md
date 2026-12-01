![Flutter CI](https://github.com/AlanIsam/HotelReservation_Snoopy-Doggy/actions/workflows/ci.yml/badge.svg)

# Serene Stay – Hotel Reservation App (Lab 6)

TMA3084 Software Engineering Lab – Lesson 08, Lab Exercise 6.1 and Vibe Coding Task 6.
Team: Snoopy-Doggy.

## Screens

| Page | File | Widgets used |
|------|------|--------------|
| Sign up | `lib/signup_page.dart` | Form, TextFormField validators, Checkbox, SnackBar |
| Log in | `lib/login_page.dart` | Form, obscured password toggle, Switch |
| Dashboard (booking form) | `lib/dashboard_page.dart` | Date picker, time picker, SegmentedButton, RadioGroup, Checkbox, Slider, Switch, AlertDialog, SnackBar |
| Room list | `lib/room_list_page.dart` | ExpansionPanelList.radio, Chip, SnackBar |

Validators live in `lib/validators.dart` (required, email, phone, guests, password, confirm, check-in, check-out).

## Run and test

```
flutter pub get
flutter run
flutter test --coverage
```

## CI

`.github/workflows/ci.yml` checks formatting, runs `flutter analyze`, runs `flutter test --coverage`,
fails the build below **60 %** line coverage, and uploads the HTML report as the `coverage-report`
artifact (Actions → run → Artifacts).

## Release

`v0.2.0-prototype` – see the GitHub Releases page.

AI usage and test evidence: [`docs/LOGAI.md`](docs/LOGAI.md), [`docs/LOGTEST.md`](docs/LOGTEST.md).
