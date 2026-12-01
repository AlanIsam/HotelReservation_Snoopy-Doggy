import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signup validates every field', (tester) async {
    await tester.pumpWidget(const HotelApp());
    await tapText(tester, 'Sign Up');
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Phone is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('signup -> login -> dashboard -> rooms -> logout', (
    tester,
  ) async {
    await tester.pumpWidget(const HotelApp());

    await tester.enterText(find.byKey(const Key('signupName')), 'Aminah');
    await tester.enterText(
      find.byKey(const Key('signupEmail')),
      'aminah@mail.com',
    );
    await tester.enterText(find.byKey(const Key('signupPhone')), '0123456789');
    await tester.enterText(
      find.byKey(const Key('signupPassword')),
      'secret123',
    );
    await tester.enterText(find.byKey(const Key('signupConfirm')), 'secret12');
    await tapText(tester, 'Sign Up');
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('signupConfirm')), 'secret123');
    await tapText(tester, 'Sign Up');
    expect(find.text('Please accept the terms'), findsOneWidget);

    await tapText(tester, 'I agree to the hotel terms');
    await tapText(tester, 'Sign Up');
    expect(find.text('Welcome back'), findsOneWidget);

    await tapText(tester, 'Log In');
    expect(find.text('Email is required'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('loginEmail')),
      'aminah@mail.com',
    );
    await tester.enterText(find.byKey(const Key('loginPassword')), 'secret123');
    await tester.tap(find.byTooltip('Show password'));
    await tester.tap(find.text('Remember me'));
    await tapText(tester, 'Log In');
    expect(find.text('Book Your Stay'), findsOneWidget);

    await tester.tap(find.byTooltip('Rooms'));
    await tester.pumpAndSettle();
    expect(find.text('Our Rooms'), findsOneWidget);
    await tapText(tester, 'Executive Suite');
    expect(find.text('Sea view balcony'), findsOneWidget);
    await tapText(tester, 'Select Executive Suite');
    expect(find.text('Executive Suite selected'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cancel');
    expect(find.text('Book Your Stay'), findsOneWidget);
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tapText(tester, 'New guest? Create an account');
    expect(find.text('Create your guest account'), findsOneWidget);
  });
}
