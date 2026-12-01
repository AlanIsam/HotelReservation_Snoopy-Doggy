import 'package:material_ui/material_ui.dart';

import 'main.dart';

class Room {
  const Room(this.name, this.icon, this.rate, this.size, this.amenities);

  final String name;
  final IconData icon;
  final int rate;
  final String size;
  final List<String> amenities;
}

const rooms = [
  Room('Single Room', Icons.single_bed, 180, '22 m²', [
    'Queen bed',
    'City view',
    'Free Wi-Fi',
  ]),
  Room('Double Room', Icons.bed, 260, '32 m²', [
    'King or twin beds',
    'Garden view',
    'Mini bar',
    'Free Wi-Fi',
  ]),
  Room('Executive Suite', Icons.king_bed, 480, '58 m²', [
    'Separate living room',
    'Sea view balcony',
    'Lounge access',
    'Bathtub',
  ]),
  Room('Family Room', Icons.family_restroom, 340, '45 m²', [
    'Two queen beds',
    'Kids corner',
    'Free breakfast for kids',
  ]),
];

class RoomListPage extends StatelessWidget {
  const RoomListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Our Rooms')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          // .radio keeps only one panel open at a time.
          child: ExpansionPanelList.radio(
            expandedHeaderPadding: EdgeInsets.zero,
            children: [
              for (final room in rooms)
                ExpansionPanelRadio(
                  value: room.name,
                  canTapOnHeader: true,
                  headerBuilder: (_, _) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: navy,
                      child: Icon(room.icon, color: gold),
                    ),
                    title: Text(
                      room.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('RM ${room.rate} / night  •  ${room.size}'),
                  ),
                  body: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final a in room.amenities)
                              Chip(label: Text(a)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text('${room.name} selected'),
                                ),
                              );
                            Navigator.pop(context);
                          },
                          child: Text('Select ${room.name}'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
