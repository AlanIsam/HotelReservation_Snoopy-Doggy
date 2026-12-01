// Vibe Coding Task 6 - one testWidgets per acceptance criterion (AC1-AC4)
// for: "The guest shall be able to book a room by entering name, email,
// check-in and check-out dates."

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/dashboard_page.dart';
import 'package:material_ui/material_ui.dart';

final checkIn = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 3));

Future<void> pumpForm(
  WidgetTester tester, {
  DateTime? inDate,
  DateTime? outDate,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: DashboardPage(initialCheckIn: inDate, initialCheckOut: outDate),
    ),
  );
}

Future<void> tapBook(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Book Now'));
  await tester.tap(find.text('Book Now'));
  await tester.pump();
}

void main() {
  testWidgets('AC1: empty name shows "Guest name is required"', (tester) async {
    await pumpForm(tester);
    await tapBook(tester);
    expect(find.text('Guest name is required'), findsOneWidget);
  });

  testWidgets('AC1: no name error when guest name is filled', (tester) async {
    await pumpForm(tester);
    await tester.enterText(find.byKey(const Key('guestName')), 'Aminah');
    await tapBook(tester);
    expect(find.text('Guest name is required'), findsNothing);
  });

  testWidgets('AC2: email without "@" shows "Enter a valid email"', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(
      find.byKey(const Key('guestEmail')),
      'aminah.mail.com',
    );
    await tapBook(tester);
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('AC3: check-out not after check-in shows error', (tester) async {
    await pumpForm(tester, inDate: checkIn, outDate: checkIn);
    await tapBook(tester);
    expect(find.text('Check-out must be after check-in'), findsOneWidget);
  });

  testWidgets('AC3: missing dates show date errors', (tester) async {
    await pumpForm(tester);
    await tapBook(tester);
    expect(find.text('Select a check-in date'), findsOneWidget);
    expect(find.text('Select a check-out date'), findsOneWidget);
  });

  testWidgets('guests below 1 shows error', (tester) async {
    await pumpForm(tester);
    await tester.enterText(find.byKey(const Key('guests')), '0');
    await tapBook(tester);
    expect(find.text('At least 1 guest'), findsOneWidget);
  });

  testWidgets('AC4: all fields valid shows confirmation SnackBar', (
    tester,
  ) async {
    await pumpForm(
      tester,
      inDate: checkIn,
      outDate: checkIn.add(const Duration(days: 2)),
    );
    await tester.enterText(find.byKey(const Key('guestName')), 'Aminah');
    await tester.enterText(
      find.byKey(const Key('guestEmail')),
      'aminah@mail.com',
    );
    await tapBook(tester);
    expect(find.byType(SnackBar), findsOneWidget);
    // Double room RM 260 x 2 nights.
    expect(
      find.text('Booking confirmed for Aminah - 2 night(s), RM 520'),
      findsOneWidget,
    );
  });

  testWidgets('room type, extras and total update together', (tester) async {
    await pumpForm(
      tester,
      inDate: checkIn,
      outDate: checkIn.add(const Duration(days: 1)),
    );
    expect(find.text('Estimated total: RM 260'), findsOneWidget);

    await tester.ensureVisible(find.text('Suite'));
    await tester.tap(find.text('Suite'));
    await tester.pump();
    await tester.ensureVisible(find.text('Breakfast'));
    await tester.tap(find.text('Breakfast'));
    await tester.pump();
    expect(find.text('Estimated total: RM 515'), findsOneWidget);

    await tester.tap(find.text('Breakfast'));
    await tester.pump();
    expect(find.text('Estimated total: RM 480'), findsOneWidget);
  });

  testWidgets('bed radio, switch and slider change state', (tester) async {
    await pumpForm(tester);
    await tester.ensureVisible(find.text('King bed'));
    await tester.tap(find.text('King bed'));
    await tester.pump();
    final king = tester.widget<RadioGroup<String>>(
      find.byType(RadioGroup<String>),
    );
    expect(king.groupValue, 'King');

    await tester.tap(find.text('Non-smoking room'));
    await tester.pump();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );

    await tester.ensureVisible(find.byType(Slider));
    await tester.tap(find.byType(Slider));
    await tester.pump();
    expect(find.text('Max nightly budget: RM 300'), findsNothing);
  });

  testWidgets('date picker fills check-in and check-out', (tester) async {
    await pumpForm(tester);
    await tester.ensureVisible(find.byKey(const Key('checkIn')));
    await tester.tap(find.byKey(const Key('checkIn')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('checkOut')));
    await tester.tap(find.byKey(const Key('checkOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Check-out defaults to the day after check-in: one night of a double.
    expect(find.text('Estimated total: RM 260'), findsOneWidget);
  });

  testWidgets('time picker sets arrival time', (tester) async {
    await pumpForm(tester);
    expect(find.text('Not set'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('arrivalTime')));
    await tester.tap(find.byKey(const Key('arrivalTime')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Not set'), findsNothing);
  });
}
