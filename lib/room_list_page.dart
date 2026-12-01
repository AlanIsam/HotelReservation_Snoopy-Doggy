import 'package:material_ui/material_ui.dart';

import 'main.dart';

class Room {
  const Room(
    this.name,
    this.type,
    this.icon,
    this.rate,
    this.size,
    this.image,
    this.description,
    this.facilities,
    this.amenities,
  );

  final String name;
  final String type;
  final IconData icon;
  final int rate;
  final String size;
  final String image;
  final String description;
  final Set<String> facilities;
  final List<String> amenities;
}

const facilityIcons = {
  'Wi-Fi': Icons.wifi,
  'Breakfast': Icons.free_breakfast_outlined,
  'Parking': Icons.local_parking,
  'Swimming pool': Icons.pool,
};

const roomTypes = ['All', 'Single', 'Double', 'Suite', 'Family'];

const rooms = [
  Room(
    'Single Room',
    'Single',
    Icons.single_bed,
    180,
    '22 m²',
    '$unsplash/photo-1631049307264-da0ec9d70304',
    'A cosy room for solo travellers with a work desk and rain shower.',
    {'Wi-Fi', 'Parking'},
    ['Queen bed', 'City view', 'Work desk'],
  ),
  Room(
    'Double Room',
    'Double',
    Icons.bed,
    260,
    '32 m²',
    '$unsplash/photo-1590490360182-c33d57733427',
    'Bright room for couples overlooking the hotel garden.',
    {'Wi-Fi', 'Breakfast', 'Parking'},
    ['King or twin beds', 'Garden view', 'Mini bar'],
  ),
  Room(
    'Executive Suite',
    'Suite',
    Icons.king_bed,
    480,
    '58 m²',
    '$unsplash/photo-1578683010236-d716f9a3f461',
    'Spacious suite with a separate living room and private balcony.',
    {'Wi-Fi', 'Breakfast', 'Parking', 'Swimming pool'},
    ['Separate living room', 'Sea view balcony', 'Lounge access', 'Bathtub'],
  ),
  Room(
    'Family Room',
    'Family',
    Icons.family_restroom,
    340,
    '45 m²',
    '$unsplash/photo-1566665797739-1674de7a421a',
    'Room for the whole family with a kids corner, close to the pool.',
    {'Wi-Fi', 'Breakfast', 'Swimming pool'},
    ['Two queen beds', 'Kids corner', 'Free breakfast for kids'],
  ),
];

/// Network photo with an icon fallback (offline, or in widget tests).
Widget roomImage(String url, {double? width, required double height}) {
  return Image.network(
    '$url?w=800&q=70',
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => Container(
      width: width,
      height: height,
      color: navy,
      child: const Icon(Icons.hotel, color: gold),
    ),
  );
}

class RoomListPage extends StatefulWidget {
  const RoomListPage({super.key});

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  double _maxPrice = 500;
  String _type = 'All';
  final Set<String> _facilities = {};

  bool _matches(Room r) =>
      r.rate <= _maxPrice &&
      (_type == 'All' || r.type == _type) &&
      r.facilities.containsAll(_facilities);

  Widget _filters() {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Max price: RM ${_maxPrice.round()} / night',
              style: const TextStyle(fontWeight: FontWeight.w700, color: navy),
            ),
            Slider(
              key: const Key('priceSlider'),
              min: 100,
              max: 500,
              divisions: 8,
              activeColor: gold,
              label: 'RM ${_maxPrice.round()}',
              value: _maxPrice,
              onChanged: (v) => setState(() => _maxPrice = v),
            ),
            const Text(
              'Room type',
              style: TextStyle(fontWeight: FontWeight.w700, color: navy),
            ),
            RadioGroup<String>(
              groupValue: _type,
              onChanged: (v) => setState(() => _type = v!),
              child: Wrap(
                children: [
                  for (final t in roomTypes)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<String>(value: t, activeColor: navy),
                        Text(t),
                        const SizedBox(width: 8),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Facilities',
              style: TextStyle(fontWeight: FontWeight.w700, color: navy),
            ),
            Wrap(
              children: [
                for (final f in facilityIcons.keys)
                  SizedBox(
                    width: 170,
                    child: CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: navy,
                      title: Text(f),
                      value: _facilities.contains(f),
                      onChanged: (v) => setState(
                        () => v! ? _facilities.add(f) : _facilities.remove(f),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = rooms.where(_matches).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Our Rooms')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _filters(),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No rooms match your filters.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                // .radio keeps only one panel open at a time.
                child: ExpansionPanelList.radio(
                  expandedHeaderPadding: EdgeInsets.zero,
                  children: [for (final room in shown) _panel(context, room)],
                ),
              ),
          ],
        ),
      ),
    );
  }

  ExpansionPanelRadio _panel(BuildContext context, Room room) {
    return ExpansionPanelRadio(
      value: room.name,
      canTapOnHeader: true,
      headerBuilder: (_, _) => ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: roomImage(room.image, width: 64, height: 64),
        ),
        title: Text(
          room.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${room.type}  •  RM ${room.rate} / night  •  ${room.size}',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: roomImage(room.image, width: double.infinity, height: 160),
            ),
            const SizedBox(height: 12),
            Text(room.description),
            const SizedBox(height: 12),
            const Text(
              'Facilities',
              style: TextStyle(fontWeight: FontWeight.w700, color: navy),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in room.facilities)
                  Chip(
                    avatar: Icon(facilityIcons[f], size: 18),
                    label: Text(f),
                  ),
                for (final a in room.amenities) Chip(label: Text(a)),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(content: Text('${room.name} selected')),
                  );
                Navigator.pop(context);
              },
              child: Text('Select ${room.name}'),
            ),
          ],
        ),
      ),
    );
  }
}
