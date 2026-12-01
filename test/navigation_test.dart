import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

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
}
