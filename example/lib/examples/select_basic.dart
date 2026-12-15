import 'package:material_ui/material_ui.dart';

class SelectBasic extends StatelessWidget {
  const SelectBasic({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: DropdownMenu<String>(
      expandedInsets: EdgeInsets.zero,
      requestFocusOnTap: false,
      label: const Text('State'),
      onSelected: (state) {},
      dropdownMenuEntries: const [
        DropdownMenuEntry(value: 'CA', label: 'California'),
        DropdownMenuEntry(value: 'NY', label: 'New York'),
        DropdownMenuEntry(value: 'TX', label: 'Texas'),
      ],
    ),
  );
}
