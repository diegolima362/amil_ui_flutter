import 'package:material_ui/material_ui.dart';

class SegmentedBasic extends StatefulWidget {
  const SegmentedBasic({super.key});

  @override
  State<SegmentedBasic> createState() => _SegmentedBasicState();
}

class _SegmentedBasicState extends State<SegmentedBasic> {
  String _period = 'week';

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
    segments: const [
      ButtonSegment(value: 'day', label: Text('Day')),
      ButtonSegment(value: 'week', label: Text('Week')),
      ButtonSegment(value: 'month', label: Text('Month')),
    ],
    selected: {_period},
    onSelectionChanged: (selected) => setState(() => _period = selected.single),
  );
}
