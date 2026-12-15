import 'package:material_ui/material_ui.dart';

class SegmentedMultiple extends StatefulWidget {
  const SegmentedMultiple({super.key});

  @override
  State<SegmentedMultiple> createState() => _SegmentedMultipleState();
}

class _SegmentedMultipleState extends State<SegmentedMultiple> {
  Set<String> _days = {'mon', 'wed'};

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
    multiSelectionEnabled: true,
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: 'mon', label: Text('Mon')),
      ButtonSegment(value: 'tue', label: Text('Tue')),
      ButtonSegment(value: 'wed', label: Text('Wed')),
      ButtonSegment(value: 'thu', label: Text('Thu')),
    ],
    selected: _days,
    onSelectionChanged: (days) => setState(() => _days = days),
  );
}
