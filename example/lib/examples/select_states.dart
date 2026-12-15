import 'package:material_ui/material_ui.dart';

class SelectStates extends StatefulWidget {
  const SelectStates({super.key});

  @override
  State<SelectStates> createState() => _SelectStatesState();
}

class _SelectStatesState extends State<SelectStates> {
  int? _room;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        DropdownMenu<int>(
          expandedInsets: EdgeInsets.zero,
          requestFocusOnTap: false,
          label: const Text('Room'),
          errorText: _room == null ? 'Choose a room to continue.' : null,
          onSelected: (room) => setState(() => _room = room),
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 1, label: 'Room 1'),
            DropdownMenuEntry(value: 2, label: 'Room 2'),
            DropdownMenuEntry(value: 3, label: 'Auditorium'),
          ],
        ),
        const DropdownMenu<int>(
          expandedInsets: EdgeInsets.zero,
          enabled: false,
          label: Text('Branch'),
          initialSelection: 1,
          helperText: 'Only an admin can change the branch.',
          dropdownMenuEntries: [DropdownMenuEntry(value: 1, label: 'Downtown')],
        ),
      ],
    ),
  );
}
