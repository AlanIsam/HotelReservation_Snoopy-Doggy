import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:material_ui/material_ui.dart';

Finder radio(String v) =>
    find.byWidgetPredicate((w) => w is Radio<String> && w.value == v);

void main() {
  testWidgets('room type radio, facility checkbox and price slider filter', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoomListPage()));
    for (final r in rooms) {
      expect(find.text(r.name), findsOneWidget);
    }

    await tester.tap(radio('Suite'));
    await tester.pump();
    expect(find.text('Executive Suite'), findsOneWidget);
    expect(find.text('Single Room'), findsNothing);

    await tester.tap(radio('All'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Swimming pool'));
    await tester.pump();
    expect(find.text('Family Room'), findsOneWidget);
    expect(find.text('Double Room'), findsNothing);

    // Drag the slider to the far left (RM 100): nothing is that cheap.
    await tester.drag(
      find.byKey(const Key('priceSlider')),
      const Offset(-800, 0),
    );
    await tester.pump();
    expect(find.text('No rooms match your filters.'), findsOneWidget);
  });
}
