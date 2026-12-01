import 'package:material_ui/material_ui.dart';

import 'main.dart';
import 'room_list_page.dart';
import 'validators.dart';

enum RoomType { single, double, suite }

const roomRates = {
  RoomType.single: 180,
  RoomType.double: 260,
  RoomType.suite: 480,
};
const extraRates = {'Breakfast': 35, 'Spa access': 60, 'Airport pickup': 80};

String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

class DashboardPage extends StatefulWidget {
  // Initial dates let the room list (and tests) prefill a stay.
  const DashboardPage({super.key, this.initialCheckIn, this.initialCheckOut});

  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _checkInText = TextEditingController();
  final _checkOutText = TextEditingController();
  DateTime? _checkIn;
  DateTime? _checkOut;
  TimeOfDay? _arrival;
  RoomType _room = RoomType.double;
  String _bed = 'Queen';
  final Set<String> _extras = {};
  double _budget = 300;
  bool _nonSmoking = true;

  @override
  void initState() {
    super.initState();
    _setCheckIn(widget.initialCheckIn);
    _setCheckOut(widget.initialCheckOut);
  }

  @override
  void dispose() {
    _name.dispose();
    _checkInText.dispose();
    _checkOutText.dispose();
    super.dispose();
  }

  void _setCheckIn(DateTime? d) {
    _checkIn = d;
    _checkInText.text = d == null ? '' : formatDate(d);
  }

  void _setCheckOut(DateTime? d) {
    _checkOut = d;
    _checkOutText.text = d == null ? '' : formatDate(d);
  }

  int get _nights => (_checkIn != null && _checkOut != null)
      ? _checkOut!.difference(_checkIn!).inDays
      : 0;

  int get _total {
    final extras = _extras.fold(0, (sum, e) => sum + extraRates[e]!);
    return _nights > 0 ? _nights * (roomRates[_room]! + extras) : 0;
  }

  Future<void> _pickDate({required bool checkIn}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = checkIn
        ? (_checkIn ?? today)
        : (_checkOut ?? (_checkIn ?? today).add(const Duration(days: 1)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => checkIn ? _setCheckIn(picked) : _setCheckOut(picked));
  }

  Future<void> _pickArrival() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _arrival ?? const TimeOfDay(hour: 14, minute: 0),
    );
    if (picked != null) setState(() => _arrival = picked);
  }

  void _book() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Booking confirmed for ${_name.text.trim()} - $_nights night(s), RM $_total',
          ),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Your unsaved booking details will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: gold),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _welcomeBanner() {
    const light = TextStyle(color: Colors.white70);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Positioned.fill(
            child: roomImage(
              '$unsplash/photo-1566073771259-6a8506099945',
              height: 220,
            ),
          ),
          Container(
            height: 220,
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Color(0xDD1B2A49)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Welcome back, Guest!', style: light),
                const Text(
                  'Serene Stay Resort & Spa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.location_on, color: gold, size: 16),
                    Text(' Kuching, Sarawak   ', style: light),
                    Icon(Icons.star, color: gold, size: 16),
                    Text(' 4.8 (1,240 reviews)', style: light),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: navy,
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/rooms'),
                      icon: const Icon(Icons.meeting_room_outlined),
                      label: const Text('View rooms'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Your Stay'),
        actions: [
          IconButton(
            tooltip: 'Rooms',
            icon: const Icon(Icons.meeting_room_outlined),
            onPressed: () => Navigator.pushNamed(context, '/rooms'),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _welcomeBanner(),
              _section('Guest details', Icons.person_outline, [
                TextFormField(
                  key: const Key('guestName'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Guest name'),
                  validator: (v) => requiredField(v, 'Guest name is required'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('guestEmail'),
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: validateEmail,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('guests'),
                  initialValue: '1',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of guests',
                  ),
                  validator: validateGuests,
                ),
              ]),
              _section('Your stay', Icons.calendar_month, [
                TextFormField(
                  key: const Key('checkIn'),
                  controller: _checkInText,
                  readOnly: true,
                  onTap: () => _pickDate(checkIn: true),
                  decoration: const InputDecoration(
                    labelText: 'Check-in',
                    suffixIcon: Icon(Icons.event),
                  ),
                  validator: (_) => validateCheckIn(_checkIn),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('checkOut'),
                  controller: _checkOutText,
                  readOnly: true,
                  onTap: () => _pickDate(checkIn: false),
                  decoration: const InputDecoration(
                    labelText: 'Check-out',
                    suffixIcon: Icon(Icons.event_available),
                  ),
                  validator: (_) => validateCheckOut(_checkIn, _checkOut),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule, color: navy),
                  title: const Text('Estimated arrival'),
                  subtitle: Text(_arrival?.format(context) ?? 'Not set'),
                  trailing: IconButton(
                    key: const Key('arrivalTime'),
                    tooltip: 'Pick arrival time',
                    icon: const Icon(Icons.access_time),
                    onPressed: _pickArrival,
                  ),
                ),
              ]),
              _section('Room', Icons.king_bed_outlined, [
                SegmentedButton<RoomType>(
                  segments: const [
                    ButtonSegment(
                      value: RoomType.single,
                      label: Text('Single'),
                      icon: Icon(Icons.bed),
                    ),
                    ButtonSegment(
                      value: RoomType.double,
                      label: Text('Double'),
                    ),
                    ButtonSegment(value: RoomType.suite, label: Text('Suite')),
                  ],
                  selected: {_room},
                  onSelectionChanged: (s) => setState(() => _room = s.first),
                ),
                const SizedBox(height: 8),
                RadioGroup<String>(
                  groupValue: _bed,
                  onChanged: (v) => setState(() => _bed = v!),
                  child: Column(
                    children: [
                      for (final bed in ['Queen', 'King', 'Twin'])
                        RadioListTile<String>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: navy,
                          value: bed,
                          title: Text('$bed bed'),
                        ),
                    ],
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: gold,
                  title: const Text('Non-smoking room'),
                  value: _nonSmoking,
                  onChanged: (v) => setState(() => _nonSmoking = v),
                ),
              ]),
              _section('Extras', Icons.room_service_outlined, [
                for (final e in extraRates.keys)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: navy,
                    title: Text(e),
                    secondary: Text('+RM ${extraRates[e]}/night'),
                    value: _extras.contains(e),
                    onChanged: (v) =>
                        setState(() => v! ? _extras.add(e) : _extras.remove(e)),
                  ),
                const SizedBox(height: 8),
                Text('Max nightly budget: RM ${_budget.round()}'),
                Slider(
                  min: 100,
                  max: 1000,
                  divisions: 9,
                  activeColor: gold,
                  label: 'RM ${_budget.round()}',
                  value: _budget,
                  onChanged: (v) => setState(() => _budget = v),
                ),
              ]),
              Text(
                'Estimated total: RM $_total',
                key: const Key('total'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: navy,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _book,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Book Now'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
