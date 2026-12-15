import 'package:material_ui/material_ui.dart';

class SwitchBasic extends StatefulWidget {
  const SwitchBasic({super.key});

  @override
  State<SwitchBasic> createState() => _SwitchBasicState();
}

class _SwitchBasicState extends State<SwitchBasic> {
  bool _reminders = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SwitchListTile(
      title: const Text('Appointment reminders'),
      subtitle: const Text('A notice the day before.'),
      value: _reminders,
      onChanged: (reminders) => setState(() => _reminders = reminders),
    ),
  );
}
